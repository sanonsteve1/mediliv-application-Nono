enum HealthCenterType {
  tous,
  hopital,
  clinique,
  centreMedical,
  centreDeSante,
  laboratoire,
}

extension HealthCenterTypeX on HealthCenterType {
  String get labelFr {
    switch (this) {
      case HealthCenterType.tous:
        return 'Tous';
      case HealthCenterType.hopital:
        return 'Hôpitaux';
      case HealthCenterType.clinique:
        return 'Cliniques';
      case HealthCenterType.centreMedical:
        return 'Centres médicaux';
      case HealthCenterType.centreDeSante:
        return 'Centres de santé';
      case HealthCenterType.laboratoire:
        return 'Laboratoires';
    }
  }

  String get singularFr {
    switch (this) {
      case HealthCenterType.tous:
        return 'Établissement';
      case HealthCenterType.hopital:
        return 'Hôpital';
      case HealthCenterType.clinique:
        return 'Clinique';
      case HealthCenterType.centreMedical:
        return 'Centre médical';
      case HealthCenterType.centreDeSante:
        return 'Centre de santé';
      case HealthCenterType.laboratoire:
        return 'Laboratoire';
    }
  }
}

class HealthCenter {
  const HealthCenter({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.district,
    required this.city,
    required this.phoneNumber,
    this.services = const [],
    this.openingHours,
    this.hasEmergencyService,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String name;
  final HealthCenterType type;
  final String address;
  final String district;
  final String city;
  final String phoneNumber;
  final List<String> services;
  final String? openingHours;
  /// null = non vérifié - ne jamais afficher comme urgence 24h/24.
  final bool? hasEmergencyService;
  final double? latitude;
  final double? longitude;
}
