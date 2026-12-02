import 'package:mediliv/features/order/domain/models/order_status.dart';
import 'package:mediliv/features/order/domain/models/payment_method.dart';
import 'package:mediliv/features/order/domain/models/payment_status.dart';
import 'package:mediliv/features/order/domain/models/reception_mode.dart';

/// Correspondance entre les enums Flutter et les codes du backend Spring Boot.

extension OrderStatusApi on OrderStatus {
  String get apiCode {
    switch (this) {
      case OrderStatus.enAttente:
        return 'EN_ATTENTE';
      case OrderStatus.confirmee:
        return 'CONFIRMEE';
      case OrderStatus.enPreparation:
        return 'EN_PREPARATION';
      case OrderStatus.preteAEtreRecuperee:
        return 'PRETE_A_ETRE_RECUPEREE';
      case OrderStatus.enCoursDeLivraison:
        return 'EN_COURS_DE_LIVRAISON';
      case OrderStatus.livree:
        return 'LIVREE';
      case OrderStatus.annulee:
        return 'ANNULEE';
    }
  }

  static OrderStatus fromApi(String? code) {
    switch ((code ?? '').trim().toUpperCase()) {
      case 'CONFIRMEE':
        return OrderStatus.confirmee;
      case 'EN_PREPARATION':
        return OrderStatus.enPreparation;
      case 'PRETE_A_ETRE_RECUPEREE':
        return OrderStatus.preteAEtreRecuperee;
      case 'EN_COURS_DE_LIVRAISON':
        return OrderStatus.enCoursDeLivraison;
      case 'LIVREE':
        return OrderStatus.livree;
      case 'ANNULEE':
        return OrderStatus.annulee;
      case 'EN_ATTENTE':
      default:
        return OrderStatus.enAttente;
    }
  }

  /// Retourne `null` si le code est inconnu (utile pour l'historique).
  static OrderStatus? tryFromApi(String? code) {
    final normalized = (code ?? '').trim().toUpperCase();
    for (final status in OrderStatus.values) {
      if (status.apiCode == normalized) return status;
    }
    return null;
  }
}

extension ReceptionModeApi on ReceptionMode {
  String get apiCode {
    switch (this) {
      case ReceptionMode.homeDelivery:
        return 'LIVRAISON';
      case ReceptionMode.pickupPoint:
        return 'RETRAIT';
    }
  }

  static ReceptionMode fromApi(String? code) {
    return (code ?? '').trim().toUpperCase() == 'RETRAIT'
        ? ReceptionMode.pickupPoint
        : ReceptionMode.homeDelivery;
  }
}

extension PaymentMethodApi on PaymentMethodType {
  String get apiCode {
    switch (this) {
      case PaymentMethodType.orangeMoney:
        return 'ORANGE_MONEY';
      case PaymentMethodType.moovMoney:
        return 'MOOV_MONEY';
      case PaymentMethodType.cashOnDelivery:
        return 'PAIEMENT_LIVRAISON';
    }
  }

  static PaymentMethodType? fromApi(String? code) {
    switch ((code ?? '').trim().toUpperCase()) {
      case 'ORANGE_MONEY':
        return PaymentMethodType.orangeMoney;
      case 'MOOV_MONEY':
        return PaymentMethodType.moovMoney;
      case 'PAIEMENT_LIVRAISON':
        return PaymentMethodType.cashOnDelivery;
      default:
        return null;
    }
  }
}

extension PaymentStatusApi on PaymentStatus {
  String get apiCode {
    switch (this) {
      case PaymentStatus.enAttente:
        return 'EN_ATTENTE';
      case PaymentStatus.enCours:
        return 'EN_COURS';
      case PaymentStatus.paye:
        return 'PAYE';
      case PaymentStatus.echec:
        return 'ECHEC';
      case PaymentStatus.rembourse:
        return 'REMBOURSE';
      case PaymentStatus.paiementALaLivraison:
        return 'PAIEMENT_A_LA_LIVRAISON';
    }
  }

  static PaymentStatus fromApi(String? code) {
    switch ((code ?? '').trim().toUpperCase()) {
      case 'PAYE':
        return PaymentStatus.paye;
      case 'EN_COURS':
        return PaymentStatus.enCours;
      case 'ECHEC':
        return PaymentStatus.echec;
      case 'REMBOURSE':
        return PaymentStatus.rembourse;
      case 'PAIEMENT_A_LA_LIVRAISON':
        return PaymentStatus.paiementALaLivraison;
      case 'EN_ATTENTE':
      default:
        return PaymentStatus.enAttente;
    }
  }
}

final RegExp _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

bool isUuid(String? value) => value != null && _uuidPattern.hasMatch(value);

/// Montant FCFA (double côté UI) → entier (Long côté backend).
int toApiAmount(double value) => value.round();

/// Long/num/String backend → double côté UI.
double fromApiAmount(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
