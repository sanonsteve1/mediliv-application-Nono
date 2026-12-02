class UserAddress {
  const UserAddress({
    required this.id,
    required this.userId,
    required this.label,
    required this.city,
    required this.district,
    required this.street,
    this.landmark,
    this.phoneNumber,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  final String id;
  final String userId;
  final String label;
  final String city;
  final String district;
  final String street;
  final String? landmark;
  final String? phoneNumber;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  UserAddress copyWith({
    String? label,
    String? city,
    String? district,
    String? street,
    String? landmark,
    String? phoneNumber,
    double? latitude,
    double? longitude,
    bool? isDefault,
  }) {
    return UserAddress(
      id: id,
      userId: userId,
      label: label ?? this.label,
      city: city ?? this.city,
      district: district ?? this.district,
      street: street ?? this.street,
      landmark: landmark ?? this.landmark,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
