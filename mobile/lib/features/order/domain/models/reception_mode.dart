enum ReceptionMode {
  homeDelivery,
  pickupPoint,
}

extension ReceptionModeX on ReceptionMode {
  String get labelFr {
    switch (this) {
      case ReceptionMode.homeDelivery:
        return 'Livraison à domicile';
      case ReceptionMode.pickupPoint:
        return 'Retrait en point de vente';
    }
  }
}
