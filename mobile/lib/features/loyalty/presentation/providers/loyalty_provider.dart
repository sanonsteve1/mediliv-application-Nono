import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/features/home/presentation/providers/home_provider.dart';
import 'package:mediliv/features/loyalty/data/loyalty_service.dart';
import 'package:mediliv/features/loyalty/data/repositories/api_loyalty_repository.dart';
import 'package:mediliv/features/loyalty/domain/models/loyalty_enums.dart';
import 'package:mediliv/features/loyalty/domain/models/loyalty_models.dart';

final loyaltyServiceProvider = Provider<LoyaltyService>((ref) {
  return LoyaltyService();
});

final apiLoyaltyRepositoryProvider = Provider<ApiLoyaltyRepository>((ref) {
  return ApiLoyaltyRepository(ref.watch(apiClientProvider));
});

class LoyaltyNotifier extends StateNotifier<int> {
  LoyaltyNotifier(this._service, this._ref) : super(0) {
    final user = _ref.read(userSessionProvider);
    _service.syncMemberName(user.firstName, user.lastName);
    _syncFromApi();
    _ref.listen<AsyncValue<AuthSession?>>(sessionProvider, (previous, next) {
      next.whenData((_) => _syncFromApi());
    });
  }

  final LoyaltyService _service;
  final Ref _ref;

  Future<void> _syncFromApi() async {
    final auth = await _ref.read(sessionProvider.future);
    if (auth == null) return;
    try {
      final repo = _ref.read(apiLoyaltyRepositoryProvider);

      List<LoyaltyReward>? rewards;
      try {
        rewards = await repo.fetchRewards();
      } catch (_) {}

      LoyaltyProgramConfig? config;
      try {
        final levels = await repo.fetchLevels();
        config = await repo.fetchProgramConfig(
          levels.isEmpty ? _service.config.levels : levels,
        );
      } catch (_) {}

      final account = await repo.fetchAccountForUser(auth.userId);
      if (account == null) {
        _service.hydrateProgram(config: config, rewards: rewards);
        _service.syncMemberName(auth.displayFirstName, auth.displayLastName);
        _bump();
        return;
      }
      List<LoyaltyTransaction> txs = const [];
      try {
        txs = await repo.fetchTransactions(account.id);
      } catch (_) {}
      _service.hydrateFromRemote(
        account: account.copyWith(
          memberDisplayName:
              '${auth.displayFirstName} ${auth.displayLastName}'.trim(),
        ),
        transactions: txs,
        config: config,
        rewards: rewards,
      );
      _bump();
    } catch (_) {
      // Garde le solde local (0) si l'API est indisponible.
    }
  }

  LoyaltyService get service => _service;
  LoyaltyAccount get account {
    final user = _ref.read(userSessionProvider);
    _service.syncMemberName(user.firstName, user.lastName);
    return _service.account;
  }

  LoyaltyProgramConfig get config => _service.config;
  LoyaltyQrToken get qrToken => _service.qrToken;
  LoyaltyLevel get currentLevel => _service.currentLevel;
  List<LoyaltyTransaction> get transactions => _service.transactions;
  List<LoyaltyReward> get rewards => _service.rewards;
  List<LoyaltyRedemption> get redemptions => _service.redemptions;

  void _bump() => state++;

  LoyaltyQrToken rotateQr() {
    final token = _service.rotateQrToken();
    _bump();
    return token;
  }

  LoyaltyRedemption redeem(String rewardId) {
    final key = 'redeem_${rewardId}_${DateTime.now().millisecondsSinceEpoch}';
    final result = _service.redeemReward(
      rewardId: rewardId,
      idempotencyKey: key,
    );
    _bump();
    return result;
  }

  int creditOrder({
    required String orderId,
    required double amount,
  }) {
    final points = _service.creditOrderPoints(
      orderId: orderId,
      orderAmount: amount,
      idempotencyKey: 'earn_$orderId',
    );
    _bump();
    return points;
  }

  void reverseOrder(String orderId) {
    _service.reverseOrderPoints(
      orderId: orderId,
      idempotencyKey: orderId,
    );
    _bump();
  }

  void staffCredit({required String saleReference, required int points}) {
    _service.staffCreditPoints(
      saleReference: saleReference,
      points: points,
      idempotencyKey:
          'staff_${saleReference}_${DateTime.now().millisecondsSinceEpoch}',
    );
    _bump();
  }

  LoyaltyAccount? resolveQr(String payload) =>
      _service.resolveByQrPayload(payload);

  double discountFor({
    required LoyaltyRedemption redemption,
    required double eligibleAmount,
    required double deliveryFee,
  }) {
    return _service.applyRewardDiscount(
      redemption: redemption,
      eligibleAmount: eligibleAmount,
      deliveryFee: deliveryFee,
    );
  }

  void markRedemptionUsed(String id) {
    _service.markRedemptionUsed(id);
    _bump();
  }
}

final loyaltyProvider =
    StateNotifierProvider<LoyaltyNotifier, int>((ref) {
  return LoyaltyNotifier(ref.watch(loyaltyServiceProvider), ref);
});

final loyaltyAccountProvider = Provider<LoyaltyAccount>((ref) {
  ref.watch(loyaltyProvider);
  return ref.watch(loyaltyProvider.notifier).account;
});

final loyaltyConfigProvider = Provider<LoyaltyProgramConfig>((ref) {
  ref.watch(loyaltyProvider);
  return ref.watch(loyaltyProvider.notifier).config;
});

final loyaltyLevelProvider = Provider<LoyaltyLevel>((ref) {
  ref.watch(loyaltyProvider);
  return ref.watch(loyaltyProvider.notifier).currentLevel;
});

final loyaltyQrProvider = Provider<LoyaltyQrToken>((ref) {
  ref.watch(loyaltyProvider);
  return ref.watch(loyaltyProvider.notifier).qrToken;
});

final loyaltyTransactionsProvider = Provider<List<LoyaltyTransaction>>((ref) {
  ref.watch(loyaltyProvider);
  return ref.watch(loyaltyProvider.notifier).transactions;
});

final loyaltyRewardsProvider = Provider<List<LoyaltyReward>>((ref) {
  ref.watch(loyaltyProvider);
  return ref.watch(loyaltyProvider.notifier).rewards;
});

final loyaltyHistoryFilterProvider =
    StateProvider<LoyaltyHistoryFilter>((ref) => LoyaltyHistoryFilter.toutes);

final filteredLoyaltyTransactionsProvider =
    Provider<List<LoyaltyTransaction>>((ref) {
  final filter = ref.watch(loyaltyHistoryFilterProvider);
  final list = ref.watch(loyaltyTransactionsProvider);
  switch (filter) {
    case LoyaltyHistoryFilter.toutes:
      return list;
    case LoyaltyHistoryFilter.gagnes:
      return list
          .where((t) => t.transactionType == LoyaltyTransactionType.gagne)
          .toList();
    case LoyaltyHistoryFilter.utilises:
      return list
          .where((t) => t.transactionType == LoyaltyTransactionType.utilise)
          .toList();
    case LoyaltyHistoryFilter.expires:
      return list
          .where((t) => t.transactionType == LoyaltyTransactionType.expire)
          .toList();
    case LoyaltyHistoryFilter.annules:
      return list
          .where(
            (t) =>
                t.transactionType == LoyaltyTransactionType.annule ||
                t.transactionType == LoyaltyTransactionType.reverse,
          )
          .toList();
  }
});

final selectedCheckoutRedemptionProvider =
    StateProvider<LoyaltyRedemption?>((ref) => null);

final availableCheckoutRedemptionsProvider =
    Provider<List<LoyaltyRedemption>>((ref) {
  ref.watch(loyaltyProvider);
  return ref
      .watch(loyaltyProvider.notifier)
      .redemptions
      .where((r) => r.status == LoyaltyRewardStatus.disponible)
      .toList();
});

final lastEarnedLoyaltyPointsProvider = StateProvider<int>((ref) => 0);
