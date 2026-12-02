import 'package:mediliv/features/order/domain/models/order_status.dart';

enum TrackingStepState { completed, current, upcoming }

class OrderTrackingEvent {
  const OrderTrackingEvent({
    required this.id,
    required this.orderId,
    required this.status,
    required this.title,
    required this.description,
    required this.createdAt,
    this.location,
  });

  final String id;
  final String orderId;
  final OrderStatus status;
  final String title;
  final String description;
  final DateTime createdAt;
  final String? location;

  String get eventDate =>
      '${createdAt.day.toString().padLeft(2, '0')}/'
      '${createdAt.month.toString().padLeft(2, '0')}/'
      '${createdAt.year}';

  String get eventTime =>
      '${createdAt.hour.toString().padLeft(2, '0')} h '
      '${createdAt.minute.toString().padLeft(2, '0')}';
}
