import 'package:mediliv/features/loyalty/domain/models/loyalty_enums.dart';

class LoyaltyLevel {
  const LoyaltyLevel({
    required this.id,
    required this.name,
    required this.minimumThreshold,
    required this.benefits,
    required this.bonusRate,
    this.isActive = true,
  });

  final String id;
  final String name;
  final int minimumThreshold;
  final List<String> benefits;
  final double bonusRate;
  final bool isActive;
}

class LoyaltyAccount {
  const LoyaltyAccount({
    required this.id,
    required this.userId,
    required this.memberNumber,
    required this.qrTokenId,
    required this.availablePoints,
    required this.pendingPoints,
    required this.totalEarnedPoints,
    required this.totalRedeemedPoints,
    required this.loyaltyLevelId,
    required this.createdAt,
    required this.updatedAt,
    this.memberDisplayName = '',
    this.pointsExpiringSoon = 0,
    this.pointsExpiringAt,
  });

  final String id;
  final String userId;
  final String memberNumber;
  final String qrTokenId;
  final int availablePoints;
  final int pendingPoints;
  final int totalEarnedPoints;
  final int totalRedeemedPoints;
  final String loyaltyLevelId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String memberDisplayName;
  final int pointsExpiringSoon;
  final DateTime? pointsExpiringAt;

  LoyaltyAccount copyWith({
    String? id,
    String? userId,
    String? memberNumber,
    String? qrTokenId,
    int? availablePoints,
    int? pendingPoints,
    int? totalEarnedPoints,
    int? totalRedeemedPoints,
    String? loyaltyLevelId,
    DateTime? updatedAt,
    String? memberDisplayName,
    int? pointsExpiringSoon,
    DateTime? pointsExpiringAt,
  }) {
    return LoyaltyAccount(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      memberNumber: memberNumber ?? this.memberNumber,
      qrTokenId: qrTokenId ?? this.qrTokenId,
      availablePoints: availablePoints ?? this.availablePoints,
      pendingPoints: pendingPoints ?? this.pendingPoints,
      totalEarnedPoints: totalEarnedPoints ?? this.totalEarnedPoints,
      totalRedeemedPoints: totalRedeemedPoints ?? this.totalRedeemedPoints,
      loyaltyLevelId: loyaltyLevelId ?? this.loyaltyLevelId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      memberDisplayName: memberDisplayName ?? this.memberDisplayName,
      pointsExpiringSoon: pointsExpiringSoon ?? this.pointsExpiringSoon,
      pointsExpiringAt: pointsExpiringAt ?? this.pointsExpiringAt,
    );
  }
}

class LoyaltyTransaction {
  const LoyaltyTransaction({
    required this.id,
    required this.accountId,
    required this.transactionType,
    required this.points,
    required this.description,
    required this.status,
    required this.createdAt,
    this.reference,
    this.expirationDate,
    this.idempotencyKey,
  });

  final String id;
  final String accountId;
  final LoyaltyTransactionType transactionType;
  final int points;
  final String description;
  final String? reference;
  final LoyaltyTransactionStatus status;
  final DateTime? expirationDate;
  final DateTime createdAt;
  final String? idempotencyKey;
}

class LoyaltyReward {
  const LoyaltyReward({
    required this.id,
    required this.name,
    required this.description,
    required this.requiredPoints,
    required this.rewardType,
    required this.rewardValue,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.usageConditions,
    this.minLevelId,
  });

  final String id;
  final String name;
  final String description;
  final int requiredPoints;
  final LoyaltyRewardType rewardType;
  /// Valeur monétaire (FCFA) ou 0 pour avantage non monétaire.
  final double rewardValue;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final String usageConditions;
  final String? minLevelId;

  LoyaltyRewardStatus statusAt(DateTime now) {
    if (!isActive) return LoyaltyRewardStatus.indisponible;
    if (now.isBefore(startDate)) return LoyaltyRewardStatus.indisponible;
    if (now.isAfter(endDate)) return LoyaltyRewardStatus.expiree;
    return LoyaltyRewardStatus.disponible;
  }
}

class LoyaltyRedemption {
  const LoyaltyRedemption({
    required this.id,
    required this.accountId,
    required this.rewardId,
    required this.pointsUsed,
    required this.redemptionCode,
    required this.status,
    required this.createdAt,
    this.expirationDate,
    this.rewardName,
    this.rewardValue = 0,
    this.rewardType,
  });

  final String id;
  final String accountId;
  final String rewardId;
  final int pointsUsed;
  final String redemptionCode;
  final LoyaltyRewardStatus status;
  final DateTime createdAt;
  final DateTime? expirationDate;
  final String? rewardName;
  final double rewardValue;
  final LoyaltyRewardType? rewardType;

  LoyaltyRedemption copyWith({LoyaltyRewardStatus? status}) {
    return LoyaltyRedemption(
      id: id,
      accountId: accountId,
      rewardId: rewardId,
      pointsUsed: pointsUsed,
      redemptionCode: redemptionCode,
      status: status ?? this.status,
      createdAt: createdAt,
      expirationDate: expirationDate,
      rewardName: rewardName,
      rewardValue: rewardValue,
      rewardType: rewardType,
    );
  }
}

class LoyaltyQrToken {
  const LoyaltyQrToken({
    required this.id,
    required this.accountId,
    required this.opaqueToken,
    required this.tokenHash,
    required this.issuedAt,
    required this.expiresAt,
    required this.status,
    this.revokedAt,
  });

  final String id;
  final String accountId;
  /// Jeton opaque présenté dans le QR (jamais d’infos personnelles).
  final String opaqueToken;
  final String tokenHash;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final DateTime? revokedAt;
  final LoyaltyQrTokenStatus status;

  /// Payload QR vérifiable côté serveur.
  String get qrPayload => 'mediliv://loyalty/v1/$opaqueToken';
}

/// Configuration administrable du programme (ne pas coder en dur côté UI).
class LoyaltyProgramConfig {
  const LoyaltyProgramConfig({
    required this.isEnabled,
    required this.amountPerPointFcfa,
    required this.pointsPerAmountUnit,
    required this.minRedemptionPoints,
    required this.pointValidityDays,
    required this.eligibleMinOrderAmount,
    required this.levels,
  });

  final bool isEnabled;
  /// Ex. 1000 FCFA → 1 unité d’attribution.
  final double amountPerPointFcfa;
  /// Points attribués par unité d’achat éligible.
  final int pointsPerAmountUnit;
  final int minRedemptionPoints;
  final int pointValidityDays;
  final double eligibleMinOrderAmount;
  final List<LoyaltyLevel> levels;

  int pointsForOrderAmount(double amount, {double bonusRate = 1}) {
    if (!isEnabled || amount < eligibleMinOrderAmount) return 0;
    if (amountPerPointFcfa <= 0) return 0;
    final units = (amount / amountPerPointFcfa).floor();
    return (units * pointsPerAmountUnit * bonusRate).round();
  }

  LoyaltyLevel levelForPoints(int lifetimePoints) {
    final active = levels.where((l) => l.isActive).toList()
      ..sort((a, b) => a.minimumThreshold.compareTo(b.minimumThreshold));
    LoyaltyLevel current = active.first;
    for (final level in active) {
      if (lifetimePoints >= level.minimumThreshold) current = level;
    }
    return current;
  }

  LoyaltyLevel? nextLevelAfter(LoyaltyLevel current) {
    final active = levels.where((l) => l.isActive).toList()
      ..sort((a, b) => a.minimumThreshold.compareTo(b.minimumThreshold));
    final idx = active.indexWhere((l) => l.id == current.id);
    if (idx < 0 || idx >= active.length - 1) return null;
    return active[idx + 1];
  }
}
