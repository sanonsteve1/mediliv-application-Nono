import 'package:mediliv/features/order/domain/models/order.dart';
import 'package:mediliv/features/order/domain/models/order_status.dart';
import 'package:mediliv/features/order/domain/models/order_tracking_event.dart';
import 'package:mediliv/features/order/domain/models/reception_mode.dart';
import 'package:mediliv/features/order/domain/services/order_status_service.dart';

abstract class OrderTrackingService {
  List<OrderTrackingEvent> eventsFor(String orderId);
  void seedEvents(String orderId, List<OrderTrackingEvent> events);
  void appendEvent(OrderTrackingEvent event);
  List<OrderTrackingEvent> buildTimeline(Order order);
}

class InMemoryOrderTrackingService implements OrderTrackingService {
  final Map<String, List<OrderTrackingEvent>> _events = {};

  @override
  List<OrderTrackingEvent> eventsFor(String orderId) {
    final list = List<OrderTrackingEvent>.from(
      _events[orderId] ?? const <OrderTrackingEvent>[],
    );
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  @override
  void seedEvents(String orderId, List<OrderTrackingEvent> events) {
    final list = List<OrderTrackingEvent>.from(events)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _events[orderId] = list;
  }

  @override
  void appendEvent(OrderTrackingEvent event) {
    final current = List<OrderTrackingEvent>.from(
      _events[event.orderId] ?? const <OrderTrackingEvent>[],
    )..add(event);
    current.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _events[event.orderId] = current;
  }

  /// Chronologie : seules les étapes réellement enregistrées sont « terminées ».
  @override
  List<OrderTrackingEvent> buildTimeline(Order order) {
    final recorded = eventsFor(order.id);
    final blueprint =
        OrderStatusService.timelineBlueprint(order.receptionMode);

    if (order.orderStatus == OrderStatus.annulee) {
      return recorded;
    }

    return blueprint.map((status) {
      final match = recorded.where((e) => e.status == status);
      if (match.isNotEmpty) return match.first;

      return OrderTrackingEvent(
        id: 'placeholder-${order.id}-$status',
        orderId: order.id,
        status: status,
        title: OrderStatusService.timelineTitle(status, order.receptionMode),
        description: OrderStatusService.timelineDescription(
          status,
          order.receptionMode,
        ),
        createdAt: order.createdAt,
      );
    }).toList();
  }

  static OrderTrackingEvent eventForStatus({
    required Order order,
    required OrderStatus status,
    DateTime? at,
    String? location,
  }) {
    final when = at ?? DateTime.now();
    return OrderTrackingEvent(
      id: 'evt-${order.id}-${status.name}-${when.millisecondsSinceEpoch}',
      orderId: order.id,
      status: status,
      title: OrderStatusService.timelineTitle(status, order.receptionMode),
      description: OrderStatusService.timelineDescription(
        status,
        order.receptionMode,
      ),
      createdAt: when,
      location: location,
    );
  }

  static TrackingStepState stepState({
    required Order order,
    required OrderStatus step,
    required List<OrderTrackingEvent> recorded,
  }) {
    final hasEvent = recorded.any((e) => e.status == step);
    if (order.orderStatus == OrderStatus.annulee) {
      return hasEvent ? TrackingStepState.completed : TrackingStepState.upcoming;
    }
    if (!hasEvent) return TrackingStepState.upcoming;
    if (step == order.orderStatus) return TrackingStepState.current;
    final orderIndex = _rank(order.orderStatus, order.receptionMode);
    final stepIndex = _rank(step, order.receptionMode);
    if (stepIndex < orderIndex) return TrackingStepState.completed;
    if (stepIndex == orderIndex) return TrackingStepState.current;
    return TrackingStepState.upcoming;
  }

  static int _rank(OrderStatus status, ReceptionMode mode) {
    return OrderStatusService.timelineBlueprint(mode).indexOf(status);
  }
}
