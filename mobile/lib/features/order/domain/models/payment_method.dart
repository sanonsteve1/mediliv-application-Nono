enum PaymentMethodType {
  orangeMoney,
  moovMoney,
  cashOnDelivery,
}

extension PaymentMethodTypeX on PaymentMethodType {
  String get labelFr {
    switch (this) {
      case PaymentMethodType.orangeMoney:
        return 'Orange Money';
      case PaymentMethodType.moovMoney:
        return 'Moov Money';
      case PaymentMethodType.cashOnDelivery:
        return 'Paiement à la livraison';
    }
  }

  String get descriptionFr {
    switch (this) {
      case PaymentMethodType.orangeMoney:
        return 'Paiement sécurisé Orange Money via YengaPay';
      case PaymentMethodType.moovMoney:
        return 'Paiement sécurisé Moov Money via YengaPay';
      case PaymentMethodType.cashOnDelivery:
        return 'Régler votre commande à sa réception';
    }
  }

  bool get isMobileMoney =>
      this == PaymentMethodType.orangeMoney ||
      this == PaymentMethodType.moovMoney;
}
