/// Point de retrait (alimenté via `/point-vente`).
class PickupPoint {
  const PickupPoint({
    required this.id,
    required this.name,
    required this.address,
    required this.district,
    required this.hours,
    required this.isAvailable,
  });

  final String id;
  final String name;
  final String address;
  final String district;
  final String hours;
  final bool isAvailable;
}
