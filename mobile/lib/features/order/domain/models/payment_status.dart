import 'package:flutter/material.dart';
import 'package:mediliv/core/constants/app_colors.dart';

enum PaymentStatus {
  enAttente,
  enCours,
  paye,
  echec,
  rembourse,
  paiementALaLivraison,
}

extension PaymentStatusX on PaymentStatus {
  String get labelFr {
    switch (this) {
      case PaymentStatus.enAttente:
        return 'En attente de paiement';
      case PaymentStatus.enCours:
        return 'Paiement en cours';
      case PaymentStatus.paye:
        return 'Payé';
      case PaymentStatus.echec:
        return 'Échec du paiement';
      case PaymentStatus.rembourse:
        return 'Remboursé';
      case PaymentStatus.paiementALaLivraison:
        return 'Paiement à la livraison';
    }
  }

  Color get color {
    switch (this) {
      case PaymentStatus.enAttente:
        return const Color(0xFFE8A317);
      case PaymentStatus.enCours:
        return AppColors.secondary;
      case PaymentStatus.paye:
        return AppColors.primary;
      case PaymentStatus.echec:
        return AppColors.alert;
      case PaymentStatus.rembourse:
        return const Color(0xFF4C8BF5);
      case PaymentStatus.paiementALaLivraison:
        return const Color(0xFF2E8B7A);
    }
  }
}
