class ItineraryDestination {
  const ItineraryDestination({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.address,
    this.kindLabel = 'Destination',
  });

  final String name;
  final double latitude;
  final double longitude;
  final String? address;
  final String kindLabel;
}
