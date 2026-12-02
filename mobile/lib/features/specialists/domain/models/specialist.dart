class Specialist {
  const Specialist({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.specialty,
    required this.establishmentId,
    required this.establishmentName,
    required this.city,
    required this.district,
    required this.address,
    this.phoneNumber,
    this.qualifications = const [],
    this.description = '',
    this.languages = const ['Français'],
    this.consultationPrice,
    this.availabilityLabel = 'Voir les disponibilités',
    this.isActive = true,
    this.acceptsRemote = false,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String specialty;
  final String establishmentId;
  final String establishmentName;
  final String city;
  final String district;
  final String address;
  final String? phoneNumber;
  final List<String> qualifications;
  final String description;
  final List<String> languages;
  final double? consultationPrice;
  final String availabilityLabel;
  final bool isActive;
  final bool acceptsRemote;

  String get fullName => 'Dr $firstName $lastName';
  String get initials =>
      '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'
          .toUpperCase();
}
