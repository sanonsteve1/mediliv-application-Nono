import 'package:flutter/material.dart';
import 'package:mediliv/core/constants/app_colors.dart';

enum LoyaltyTransactionType {
  gagne,
  utilise,
  expire,
  annule,
  reverse,
}

extension LoyaltyTransactionTypeX on LoyaltyTransactionType {
  String get labelFr {
    switch (this) {
      case LoyaltyTransactionType.gagne:
        return 'Points gagnés';
      case LoyaltyTransactionType.utilise:
        return 'Points utilisés';
      case LoyaltyTransactionType.expire:
        return 'Points expirés';
      case LoyaltyTransactionType.annule:
        return 'Points annulés';
      case LoyaltyTransactionType.reverse:
        return 'Annulée après remboursement';
    }
  }

  bool get isCredit => this == LoyaltyTransactionType.gagne;
}

enum LoyaltyTransactionStatus {
  enAttente,
  confirmee,
  annulee,
  expiree,
  reversee,
}

extension LoyaltyTransactionStatusX on LoyaltyTransactionStatus {
  String get labelFr {
    switch (this) {
      case LoyaltyTransactionStatus.enAttente:
        return 'En attente';
      case LoyaltyTransactionStatus.confirmee:
        return 'Confirmée';
      case LoyaltyTransactionStatus.annulee:
        return 'Annulée';
      case LoyaltyTransactionStatus.expiree:
        return 'Expirée';
      case LoyaltyTransactionStatus.reversee:
        return 'Annulée après remboursement';
    }
  }
}

enum LoyaltyRewardStatus {
  disponible,
  utilisee,
  expiree,
  indisponible,
}

extension LoyaltyRewardStatusX on LoyaltyRewardStatus {
  String get labelFr {
    switch (this) {
      case LoyaltyRewardStatus.disponible:
        return 'Disponible';
      case LoyaltyRewardStatus.utilisee:
        return 'Utilisée';
      case LoyaltyRewardStatus.expiree:
        return 'Expirée';
      case LoyaltyRewardStatus.indisponible:
        return 'Indisponible';
    }
  }

  Color get color {
    switch (this) {
      case LoyaltyRewardStatus.disponible:
        return AppColors.primary;
      case LoyaltyRewardStatus.utilisee:
        return AppColors.textSecondary;
      case LoyaltyRewardStatus.expiree:
      case LoyaltyRewardStatus.indisponible:
        return AppColors.alert;
    }
  }
}

enum LoyaltyRewardType {
  bonReduction,
  reductionCommande,
  livraisonOfferte,
  avantageMembre,
  offreSpeciale,
}

extension LoyaltyRewardTypeX on LoyaltyRewardType {
  String get labelFr {
    switch (this) {
      case LoyaltyRewardType.bonReduction:
        return 'Bon de réduction';
      case LoyaltyRewardType.reductionCommande:
        return 'Réduction sur une commande';
      case LoyaltyRewardType.livraisonOfferte:
        return 'Livraison offerte';
      case LoyaltyRewardType.avantageMembre:
        return 'Avantage réservé aux membres';
      case LoyaltyRewardType.offreSpeciale:
        return 'Offre spéciale';
    }
  }
}

enum LoyaltyQrTokenStatus { actif, expire, revoque }

extension LoyaltyQrTokenStatusX on LoyaltyQrTokenStatus {
  String get labelFr {
    switch (this) {
      case LoyaltyQrTokenStatus.actif:
        return 'Actif';
      case LoyaltyQrTokenStatus.expire:
        return 'Expiré';
      case LoyaltyQrTokenStatus.revoque:
        return 'Révoqué';
    }
  }
}

enum LoyaltyHistoryFilter {
  toutes,
  gagnes,
  utilises,
  expires,
  annules,
}

extension LoyaltyHistoryFilterX on LoyaltyHistoryFilter {
  String get labelFr {
    switch (this) {
      case LoyaltyHistoryFilter.toutes:
        return 'Toutes les opérations';
      case LoyaltyHistoryFilter.gagnes:
        return 'Points gagnés';
      case LoyaltyHistoryFilter.utilises:
        return 'Points utilisés';
      case LoyaltyHistoryFilter.expires:
        return 'Points expirés';
      case LoyaltyHistoryFilter.annules:
        return 'Points annulés';
    }
  }
}
