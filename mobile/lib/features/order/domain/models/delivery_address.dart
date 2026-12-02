class DeliveryAddress {
  const DeliveryAddress({
    required this.city,
    required this.district,
    this.street = '',
    this.landmark = '',
    required this.phoneNumber,
    this.latitude,
    this.longitude,
  });

  final String city;
  final String district;
  final String street;
  final String landmark;
  final String phoneNumber;
  final double? latitude;
  final double? longitude;

  DeliveryAddress copyWith({
    String? city,
    String? district,
    String? street,
    String? landmark,
    String? phoneNumber,
    double? latitude,
    double? longitude,
  }) {
    return DeliveryAddress(
      city: city ?? this.city,
      district: district ?? this.district,
      street: street ?? this.street,
      landmark: landmark ?? this.landmark,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  String get summary => [
        if (street.isNotEmpty) street,
        district,
        city,
      ].where((part) => part.trim().isNotEmpty).join(', ');
}
