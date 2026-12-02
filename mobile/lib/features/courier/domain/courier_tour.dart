class CourierTour {
  const CourierTour({
    required this.id,
    required this.orderId,
    required this.reference,
    required this.clientName,
    required this.clientPhone,
    required this.address,
    required this.district,
    required this.amount,
    required this.cashOnDelivery,
    required this.paid,
    required this.status,
    required this.mine,
    required this.history,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String orderId;
  final String reference;
  final String clientName;
  final String clientPhone;
  final String address;
  final String district;
  final double amount;
  final bool cashOnDelivery;
  final bool paid;
  final String status;
  final bool mine;
  final bool history;
  final double? latitude;
  final double? longitude;

  String get statusLabel {
    switch (status) {
      case 'PRISE_EN_CHARGE':
        return 'Prise en charge';
      case 'EN_ROUTE':
        return 'En route';
      case 'ARRIVE':
        return 'Arrivé';
      case 'LIVREE':
        return 'Livrée';
      case 'ECHEC_ABSENT':
        return 'Client absent';
      case 'ECHEC_ADRESSE':
        return 'Adresse introuvable';
      default:
        return 'À prendre';
    }
  }

  String get paymentLabel {
    if (paid) return 'Payé';
    if (cashOnDelivery) return 'À encaisser';
    return 'Non payé';
  }

  factory CourierTour.fromJson(Map<String, dynamic> json) {
    double? numOf(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '');
    }

    return CourierTour(
      id: json['idLivraison']?.toString() ?? '',
      orderId: json['idCommande']?.toString() ?? '',
      reference: (json['numeroCommande'] ?? '').toString(),
      clientName: (json['clientNom'] ?? 'Client').toString(),
      clientPhone: (json['clientTelephone'] ?? '').toString(),
      address: (json['adresse'] ?? '').toString(),
      district: (json['quartier'] ?? '').toString(),
      amount: numOf(json['montantTotal']) ?? 0,
      cashOnDelivery: json['paiementALaLivraison'] == true,
      paid: json['paiementRegle'] == true,
      status: (json['statutLivraison'] ?? 'EN_PREPARATION').toString(),
      mine: json['mienne'] == true,
      history: json['historique'] == true,
      latitude: numOf(json['latitude']),
      longitude: numOf(json['longitude']),
    );
  }
}
