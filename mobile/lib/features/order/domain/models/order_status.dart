import 'package:flutter/material.dart';
import 'package:mediliv/core/constants/app_colors.dart';

enum OrderStatus {
  enAttente,
  confirmee,
  enPreparation,
  preteAEtreRecuperee,
  enCoursDeLivraison,
  livree,
  annulee,
}

extension OrderStatusX on OrderStatus {
  String get labelFr {
    switch (this) {
      case OrderStatus.enAttente:
        return 'En attente';
      case OrderStatus.confirmee:
        return 'Confirmée';
      case OrderStatus.enPreparation:
        return 'En préparation';
      case OrderStatus.preteAEtreRecuperee:
        return 'Prête à être récupérée';
      case OrderStatus.enCoursDeLivraison:
        return 'En cours de livraison';
      case OrderStatus.livree:
        return 'Livrée';
      case OrderStatus.annulee:
        return 'Annulée';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.enAttente:
        return const Color(0xFFE8A317);
      case OrderStatus.confirmee:
        return AppColors.secondary;
      case OrderStatus.enPreparation:
        return const Color(0xFF7B6CF6);
      case OrderStatus.preteAEtreRecuperee:
        return const Color(0xFF4C8BF5);
      case OrderStatus.enCoursDeLivraison:
        return const Color(0xFF2E8B7A);
      case OrderStatus.livree:
        return AppColors.primary;
      case OrderStatus.annulee:
        return AppColors.alert;
    }
  }
}
