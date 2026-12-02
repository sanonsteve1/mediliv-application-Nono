import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:mediliv/features/loyalty/domain/models/loyalty_enums.dart';
import 'package:mediliv/features/loyalty/domain/models/loyalty_models.dart';

/// Service fidélité - état local alimenté par l’API Spring Boot.
class LoyaltyService {
  LoyaltyService() {
    _config = _emptyConfig();
    _rewards = [];
    _bootstrapEmptyAccount();
  }

  late LoyaltyProgramConfig _config;
  late List<LoyaltyReward> _rewards;
  late LoyaltyAccount _account;
  late LoyaltyQrToken _qrToken;
  final List<LoyaltyTransaction> _transactions = [];
  final List<LoyaltyRedemption> _redemptions = [];
  final Set<String> _usedIdempotencyKeys = {};
  final Set<String> _creditedOrderIds = {};
  final _random = Random.secure();

  LoyaltyProgramConfig get config => _config;
  LoyaltyAccount get account => _account;
  List<LoyaltyReward> get rewards => List.unmodifiable(_rewards);
  List<LoyaltyTransaction> get transactions =>
      List.unmodifiable(_transactions);
  List<LoyaltyRedemption> get redemptions =>
      List.unmodifiable(_redemptions);
  LoyaltyQrToken get qrToken => _qrToken;

  LoyaltyLevel get currentLevel => _config.levels.firstWhere(
        (l) => l.id == _account.loyaltyLevelId,
        orElse: () => _config.levels.first,
      );

  static LoyaltyProgramConfig _emptyConfig() {
    return const LoyaltyProgramConfig(
      isEnabled: false,
      amountPerPointFcfa: 0,
      pointsPerAmountUnit: 0,
      minRedemptionPoints: 0,
      pointValidityDays: 365,
      eligibleMinOrderAmount: 0,
      levels: [_fallbackLevel],
    );
  }

  static const _fallbackLevel = LoyaltyLevel(
    id: 'lvl_bronze',
    name: 'Bronze',
    minimumThreshold: 0,
    benefits: [],
    bonusRate: 1,
  );

  void syncMemberName(String firstName, String lastName) {
    _account = _account.copyWith(
      memberDisplayName: '$firstName $lastName'.trim(),
    );
  }

  void _bootstrapEmptyAccount() {
    final now = DateTime.now();
    final token = _issueToken(accountId: 'loyal_local', now: now);
    _qrToken = token;
    _account = LoyaltyAccount(
      id: 'loyal_local',
      userId: '',
      memberNumber: '-',
      qrTokenId: token.id,
      availablePoints: 0,
      pendingPoints: 0,
      totalEarnedPoints: 0,
      totalRedeemedPoints: 0,
      loyaltyLevelId: _config.levels.first.id,
      createdAt: now,
      updatedAt: now,
      memberDisplayName: '',
    );
  }

  /// Met à jour la configuration du programme et le catalogue de récompenses.
  void hydrateProgram({
    LoyaltyProgramConfig? config,
    List<LoyaltyReward>? rewards,
  }) {
    if (config != null && config.levels.isNotEmpty) {
      _config = config;
    }
    if (rewards != null) {
      _rewards = List.of(rewards);
    }
  }

  /// Remplace le solde local par les données API.
  void hydrateFromRemote({
    required LoyaltyAccount account,
    List<LoyaltyTransaction> transactions = const [],
    LoyaltyProgramConfig? config,
    List<LoyaltyReward>? rewards,
  }) {
    hydrateProgram(config: config, rewards: rewards);
    final now = DateTime.now();
    final token = _issueToken(accountId: account.id, now: now);
    _qrToken = token;
    _account = account.copyWith(qrTokenId: token.id);
    _transactions
      ..clear()
      ..addAll(transactions);
  }

  String _opaqueToken() {
    final bytes = List<int>.generate(24, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  String _hash(String value) => sha256.convert(utf8.encode(value)).toString();

  LoyaltyQrToken _issueToken({
    required String accountId,
    required DateTime now,
  }) {
    final opaque = _opaqueToken();
    return LoyaltyQrToken(
      id: 'qrt_${now.millisecondsSinceEpoch}',
      accountId: accountId,
      opaqueToken: opaque,
      tokenHash: _hash(opaque),
      issuedAt: now,
      expiresAt: now.add(const Duration(days: 180)),
      status: LoyaltyQrTokenStatus.actif,
    );
  }

  /// Renouvelle le jeton QR (révoque l’ancien).
  LoyaltyQrToken rotateQrToken() {
    final now = DateTime.now();
    _qrToken = LoyaltyQrToken(
      id: _qrToken.id,
      accountId: _qrToken.accountId,
      opaqueToken: _qrToken.opaqueToken,
      tokenHash: _qrToken.tokenHash,
      issuedAt: _qrToken.issuedAt,
      expiresAt: _qrToken.expiresAt,
      revokedAt: now,
      status: LoyaltyQrTokenStatus.revoque,
    );
    final next = _issueToken(accountId: _account.id, now: now);
    _qrToken = next;
    _account = _account.copyWith(qrTokenId: next.id, updatedAt: now);
    return next;
  }

  LoyaltyAccount? resolveByQrPayload(String payload) {
    const prefix = 'mediliv://loyalty/v1/';
    if (!payload.startsWith(prefix)) return null;
    final opaque = payload.substring(prefix.length).trim();
    if (opaque.isEmpty) return null;
    if (_qrToken.status != LoyaltyQrTokenStatus.actif) return null;
    if (_qrToken.expiresAt.isBefore(DateTime.now())) return null;
    if (_hash(opaque) != _qrToken.tokenHash) return null;
    if (_qrToken.opaqueToken != opaque) return null;
    return _account;
  }

  List<LoyaltyReward> availableRewards() {
    final now = DateTime.now();
    return _rewards
        .where((r) => r.statusAt(now) == LoyaltyRewardStatus.disponible)
        .toList();
  }

  LoyaltyRedemption redeemReward({
    required String rewardId,
    required String idempotencyKey,
  }) {
    if (_usedIdempotencyKeys.contains(idempotencyKey)) {
      throw StateError('Cette opération a déjà été traitée.');
    }
    final rewardMatches = _rewards.where((r) => r.id == rewardId);
    if (rewardMatches.isEmpty) {
      throw StateError('Récompense introuvable.');
    }
    final reward = rewardMatches.first;
    final status = reward.statusAt(DateTime.now());
    if (status != LoyaltyRewardStatus.disponible) {
      throw StateError('Cette récompense n’est plus disponible.');
    }
    if (_account.availablePoints < reward.requiredPoints) {
      throw StateError(
        'Vous ne disposez pas encore d’assez de points pour cette récompense.',
      );
    }
    if (_account.availablePoints - reward.requiredPoints < 0) {
      throw StateError('Solde insuffisant.');
    }

    final now = DateTime.now();
    final code =
        'BON-${now.millisecondsSinceEpoch.toString().substring(7)}';
    final redemption = LoyaltyRedemption(
      id: 'red_${now.millisecondsSinceEpoch}',
      accountId: _account.id,
      rewardId: reward.id,
      pointsUsed: reward.requiredPoints,
      redemptionCode: code,
      status: LoyaltyRewardStatus.disponible,
      createdAt: now,
      expirationDate: now.add(const Duration(days: 30)),
      rewardName: reward.name,
      rewardValue: reward.rewardValue,
      rewardType: reward.rewardType,
    );

    _account = _account.copyWith(
      availablePoints: _account.availablePoints - reward.requiredPoints,
      totalRedeemedPoints:
          _account.totalRedeemedPoints + reward.requiredPoints,
      updatedAt: now,
    );
    _transactions.insert(
      0,
      LoyaltyTransaction(
        id: 'lt_${now.millisecondsSinceEpoch}',
        accountId: _account.id,
        transactionType: LoyaltyTransactionType.utilise,
        points: reward.requiredPoints,
        description: 'Utilisation d’une récompense - ${reward.name}',
        reference: code,
        status: LoyaltyTransactionStatus.confirmee,
        createdAt: now,
        idempotencyKey: idempotencyKey,
      ),
    );
    _redemptions.insert(0, redemption);
    _usedIdempotencyKeys.add(idempotencyKey);
    _refreshLevel();
    return redemption;
  }

  /// Crédite les points uniquement après paiement confirmé.
  int creditOrderPoints({
    required String orderId,
    required double orderAmount,
    required String idempotencyKey,
  }) {
    if (!_config.isEnabled) return 0;
    if (_creditedOrderIds.contains(orderId) ||
        _usedIdempotencyKeys.contains(idempotencyKey)) {
      return 0;
    }

    final level = currentLevel;
    final points = _config.pointsForOrderAmount(
      orderAmount,
      bonusRate: level.bonusRate,
    );
    if (points <= 0) return 0;

    final now = DateTime.now();
    _account = _account.copyWith(
      availablePoints: _account.availablePoints + points,
      totalEarnedPoints: _account.totalEarnedPoints + points,
      updatedAt: now,
    );
    _transactions.insert(
      0,
      LoyaltyTransaction(
        id: 'lt_earn_$orderId',
        accountId: _account.id,
        transactionType: LoyaltyTransactionType.gagne,
        points: points,
        description: 'Achat de produits de parapharmacie',
        reference: orderId,
        status: LoyaltyTransactionStatus.confirmee,
        expirationDate: now.add(Duration(days: _config.pointValidityDays)),
        createdAt: now,
        idempotencyKey: idempotencyKey,
      ),
    );
    _creditedOrderIds.add(orderId);
    _usedIdempotencyKeys.add(idempotencyKey);
    _refreshLevel();
    return points;
  }

  /// Retrait des points après annulation / remboursement (règle configurable).
  void reverseOrderPoints({
    required String orderId,
    required String idempotencyKey,
  }) {
    if (_usedIdempotencyKeys.contains('rev_$idempotencyKey')) return;
    final earn = _transactions.where(
      (t) =>
          t.reference == orderId &&
          t.transactionType == LoyaltyTransactionType.gagne &&
          t.status == LoyaltyTransactionStatus.confirmee,
    );
    if (earn.isEmpty) return;
    final points = earn.first.points;
    final now = DateTime.now();
    final nextAvailable =
        (_account.availablePoints - points).clamp(0, 1 << 30);
    _account = _account.copyWith(
      availablePoints: nextAvailable,
      updatedAt: now,
    );
    _transactions.insert(
      0,
      LoyaltyTransaction(
        id: 'lt_rev_$orderId',
        accountId: _account.id,
        transactionType: LoyaltyTransactionType.reverse,
        points: points,
        description: 'Annulation d’une commande - retrait des points',
        reference: orderId,
        status: LoyaltyTransactionStatus.reversee,
        createdAt: now,
        idempotencyKey: 'rev_$idempotencyKey',
      ),
    );
    _usedIdempotencyKeys.add('rev_$idempotencyKey');
    _refreshLevel();
  }

  /// Crédit magasin : exige une référence de vente validée.
  void staffCreditPoints({
    required String saleReference,
    required int points,
    required String idempotencyKey,
  }) {
    if (saleReference.trim().isEmpty) {
      throw StateError(
        'Une référence de vente ou de commande validée est obligatoire.',
      );
    }
    if (points <= 0) {
      throw StateError('Le nombre de points doit être positif.');
    }
    if (_usedIdempotencyKeys.contains(idempotencyKey)) {
      throw StateError('Cette opération a déjà été traitée.');
    }
    final now = DateTime.now();
    _account = _account.copyWith(
      availablePoints: _account.availablePoints + points,
      totalEarnedPoints: _account.totalEarnedPoints + points,
      updatedAt: now,
    );
    _transactions.insert(
      0,
      LoyaltyTransaction(
        id: 'lt_staff_$idempotencyKey',
        accountId: _account.id,
        transactionType: LoyaltyTransactionType.gagne,
        points: points,
        description: 'Opération magasin autorisée',
        reference: saleReference.trim(),
        status: LoyaltyTransactionStatus.confirmee,
        createdAt: now,
        idempotencyKey: idempotencyKey,
      ),
    );
    _usedIdempotencyKeys.add(idempotencyKey);
    _refreshLevel();
  }

  void markRedemptionUsed(String redemptionId) {
    final updated = [
      for (final r in _redemptions)
        if (r.id == redemptionId)
          r.copyWith(status: LoyaltyRewardStatus.utilisee)
        else
          r,
    ];
    _redemptions
      ..clear()
      ..addAll(updated);
  }

  /// Applique une réduction fidélité sans dépasser le montant éligible.
  double applyRewardDiscount({
    required LoyaltyRedemption redemption,
    required double eligibleAmount,
    required double deliveryFee,
  }) {
    final rewardMatches =
        _rewards.where((r) => r.id == redemption.rewardId);
    if (rewardMatches.isEmpty) return 0;
    final reward = rewardMatches.first;
    if (reward.rewardType == LoyaltyRewardType.livraisonOfferte) {
      return deliveryFee.clamp(0, eligibleAmount + deliveryFee);
    }
    if (reward.rewardValue <= 0) return 0;
    return reward.rewardValue.clamp(0, eligibleAmount);
  }

  void _refreshLevel() {
    final level = _config.levelForPoints(_account.totalEarnedPoints);
    _account = _account.copyWith(loyaltyLevelId: level.id);
  }
}
