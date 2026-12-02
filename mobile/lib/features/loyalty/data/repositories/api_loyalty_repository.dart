import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/loyalty/domain/models/loyalty_enums.dart';
import 'package:mediliv/features/loyalty/domain/models/loyalty_models.dart';

class ApiLoyaltyRepository {
  ApiLoyaltyRepository(this._api);

  final ApiClient _api;

  Future<LoyaltyAccount?> fetchAccountForUser(String userId) async {
    final data = await _api.get('/compte-fidelite/lister');
    if (data is! List) return null;

    final match = data.whereType<Map<String, dynamic>>().where((json) {
      return json['idUtilisateur']?.toString().toLowerCase() ==
          userId.toLowerCase();
    }).toList();
    if (match.isEmpty) return null;

    final json = match.first;
    final now = DateTime.now();
    return LoyaltyAccount(
      id: json['idCompteFidelite']?.toString() ?? '',
      userId: userId,
      memberNumber: (json['numeroMembre'] ?? '').toString(),
      qrTokenId: '',
      availablePoints: (json['soldePoints'] as num?)?.toInt() ?? 0,
      pendingPoints: (json['pointsEnAttente'] as num?)?.toInt() ?? 0,
      totalEarnedPoints: (json['totalPointsGagnes'] as num?)?.toInt() ?? 0,
      totalRedeemedPoints: (json['totalPointsUtilises'] as num?)?.toInt() ?? 0,
      loyaltyLevelId: json['idNiveauFidelite']?.toString() ?? 'lvl_bronze',
      createdAt:
          DateTime.tryParse(json['dateCreation']?.toString() ?? '') ?? now,
      updatedAt:
          DateTime.tryParse(json['dateModification']?.toString() ?? '') ?? now,
    );
  }

  Future<List<LoyaltyTransaction>> fetchTransactions(String compteId) async {
    final data = await _api.get('/transaction-fidelite/lister');
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .where((json) => json['idCompteFidelite']?.toString() == compteId)
        .map((json) {
      final points = (json['points'] as num?)?.toInt() ?? 0;
      final type = (json['typeTransaction']?.toString() ?? '').toUpperCase();
      return LoyaltyTransaction(
        id: json['idTransactionFidelite']?.toString() ?? '',
        accountId: compteId,
        points: points,
        description: (json['description'] ?? '').toString(),
        createdAt:
            DateTime.tryParse(json['dateCreation']?.toString() ?? '') ??
                DateTime.now(),
        transactionType: _mapType(type),
        status: LoyaltyTransactionStatus.confirmee,
        reference: json['reference']?.toString(),
      );
    }).toList();
  }

  Future<List<LoyaltyReward>> fetchRewards() async {
    final data = await _api.get('/recompense/lister');
    if (data is! List) return const [];
    final now = DateTime.now();
    return data.whereType<Map<String, dynamic>>().map((json) {
      final valeur = json['valeur'];
      return LoyaltyReward(
        id: json['idRecompense']?.toString() ?? '',
        name: (json['nom'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        requiredPoints: (json['pointsRequis'] as num?)?.toInt() ?? 0,
        rewardType: _mapRewardType(json['typeRecompense']?.toString()),
        rewardValue: valeur is num
            ? valeur.toDouble()
            : double.tryParse(valeur?.toString() ?? '') ?? 0,
        startDate: DateTime.tryParse(json['dateDebut']?.toString() ?? '') ??
            now.subtract(const Duration(days: 365)),
        endDate: DateTime.tryParse(json['dateFin']?.toString() ?? '') ??
            now.add(const Duration(days: 3650)),
        isActive: json['estActive'] as bool? ?? true,
        usageConditions: (json['conditionsUtilisation'] ?? '').toString(),
        minLevelId: json['idNiveauMinimum']?.toString(),
      );
    }).toList();
  }

  Future<List<LoyaltyLevel>> fetchLevels() async {
    final data = await _api.get('/niveau-fidelite/lister');
    if (data is! List) return const [];
    final items = data.whereType<Map<String, dynamic>>().toList()
      ..sort((a, b) {
        final oa = (a['ordreAffichage'] as num?)?.toInt() ?? 0;
        final ob = (b['ordreAffichage'] as num?)?.toInt() ?? 0;
        return oa.compareTo(ob);
      });
    return items.map((json) {
      final avantages = (json['avantages'] ?? '').toString();
      final benefits = avantages
          .split(RegExp(r'[\n;]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      final taux = json['tauxBonus'];
      final bonus = taux is num
          ? taux.toDouble()
          : double.tryParse(taux?.toString().replaceAll(',', '.') ?? '');
      return LoyaltyLevel(
        id: json['idNiveauFidelite']?.toString() ?? '',
        name: (json['nom'] ?? '').toString(),
        minimumThreshold: (json['seuilMinimum'] as num?)?.toInt() ?? 0,
        benefits: benefits,
        bonusRate: bonus ?? 1,
        isActive: json['estActif'] as bool? ?? true,
      );
    }).toList();
  }

  /// Retourne null si aucune règle active n'est configurée.
  Future<LoyaltyProgramConfig?> fetchProgramConfig(
    List<LoyaltyLevel> levels,
  ) async {
    final rulesData = await _api.get('/regle-fidelite/lister');
    if (rulesData is! List) return null;
    final rules = rulesData
        .whereType<Map<String, dynamic>>()
        .where((r) => r['estActive'] as bool? ?? true)
        .toList();
    if (rules.isEmpty) return null;
    final rule = rules.first;

    var enabled = true;
    final programsData = await _api.get('/programme-fidelite/lister');
    if (programsData is List) {
      final programs = programsData.whereType<Map<String, dynamic>>().toList();
      final programId = rule['idProgrammeFidelite']?.toString();
      final matches = programs
          .where((p) => p['idProgrammeFidelite']?.toString() == programId)
          .toList();
      final program =
          matches.isNotEmpty ? matches.first : (programs.isNotEmpty ? programs.first : null);
      if (program != null) {
        enabled = program['estActif'] as bool? ?? true;
      }
    }

    return LoyaltyProgramConfig(
      isEnabled: enabled,
      amountPerPointFcfa: (rule['montantParUnite'] as num?)?.toDouble() ?? 0,
      pointsPerAmountUnit: (rule['pointsParUnite'] as num?)?.toInt() ?? 0,
      minRedemptionPoints: (rule['seuilEchangeMinimum'] as num?)?.toInt() ?? 0,
      pointValidityDays: (rule['dureeValiditeJours'] as num?)?.toInt() ?? 365,
      eligibleMinOrderAmount:
          (rule['montantCommandeMinimum'] as num?)?.toDouble() ?? 0,
      levels: levels,
    );
  }

  LoyaltyRewardType _mapRewardType(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'BON_REDUCTION':
        return LoyaltyRewardType.bonReduction;
      case 'REDUCTION':
        return LoyaltyRewardType.reductionCommande;
      default:
        return LoyaltyRewardType.avantageMembre;
    }
  }

  LoyaltyTransactionType _mapType(String type) {
    if (type.contains('GAIN') || type.contains('CREDIT')) {
      return LoyaltyTransactionType.gagne;
    }
    if (type.contains('UTIL') || type.contains('DEBIT')) {
      return LoyaltyTransactionType.utilise;
    }
    if (type.contains('EXPIR')) {
      return LoyaltyTransactionType.expire;
    }
    if (type.contains('ANNUL')) {
      return LoyaltyTransactionType.annule;
    }
    return LoyaltyTransactionType.gagne;
  }
}
