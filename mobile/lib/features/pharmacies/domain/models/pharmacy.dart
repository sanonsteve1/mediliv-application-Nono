enum PharmacyDutyStatus {
  deGardeActuellement,
  gardeAVenir,
  gardeTerminee,
  informationAVerifier,
}

extension PharmacyDutyStatusX on PharmacyDutyStatus {
  String get labelFr {
    switch (this) {
      case PharmacyDutyStatus.deGardeActuellement:
        return 'De garde actuellement';
      case PharmacyDutyStatus.gardeAVenir:
        return 'Garde à venir';
      case PharmacyDutyStatus.gardeTerminee:
        return 'Garde terminée';
      case PharmacyDutyStatus.informationAVerifier:
        return 'Information à vérifier';
    }
  }
}

class Pharmacy {
  const Pharmacy({
    required this.id,
    required this.name,
    required this.address,
    required this.district,
    required this.city,
    required this.phoneNumber,
    this.latitude,
    this.longitude,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String address;
  final String district;
  final String city;
  final String phoneNumber;
  final double? latitude;
  final double? longitude;
  final bool isActive;
}

class PharmacyDuty {
  const PharmacyDuty({
    required this.id,
    required this.pharmacyId,
    required this.startDate,
    required this.endDate,
    required this.source,
    required this.verifiedAt,
    required this.status,
    this.isNight = false,
    this.isHoliday = false,
  });

  final String id;
  final String pharmacyId;
  final DateTime startDate;
  final DateTime endDate;
  final String source;
  final DateTime verifiedAt;
  final PharmacyDutyStatus status;
  final bool isNight;
  final bool isHoliday;
}

class PharmacyDutyView {
  const PharmacyDutyView({
    required this.pharmacy,
    required this.duty,
    this.distanceKm,
  });

  final Pharmacy pharmacy;
  final PharmacyDuty duty;
  final double? distanceKm;
}
