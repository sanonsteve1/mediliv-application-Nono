import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/features/cart/presentation/providers/cart_provider.dart';
import 'package:mediliv/features/checkout/presentation/providers/checkout_provider.dart';
import 'package:mediliv/features/order/data/repositories/api_order_repository.dart';
import 'package:mediliv/features/order/data/repositories/api_pickup_repository.dart';
import 'package:mediliv/features/order/domain/models/order.dart';
import 'package:mediliv/features/order/domain/models/order_item.dart';
import 'package:mediliv/features/order/domain/models/order_status.dart';
import 'package:mediliv/features/order/domain/models/order_tracking_event.dart';
import 'package:mediliv/features/order/domain/models/payment_method.dart';
import 'package:mediliv/features/order/domain/models/payment_status.dart';
import 'package:mediliv/features/order/domain/models/pickup_point.dart';
import 'package:mediliv/features/order/domain/models/reception_mode.dart';
import 'package:mediliv/features/order/domain/services/order_status_service.dart';
import 'package:mediliv/features/order/domain/services/order_tracking_service.dart';

enum OrdersFilter {
  toutes,
  enAttente,
  confirmees,
  enPreparation,
  enCoursDeLivraison,
  livrees,
  annulees,
}

extension OrdersFilterX on OrdersFilter {
  String get labelFr {
    switch (this) {
      case OrdersFilter.toutes:
        return 'Toutes';
      case OrdersFilter.enAttente:
        return 'En attente';
      case OrdersFilter.confirmees:
        return 'Confirmées';
      case OrdersFilter.enPreparation:
        return 'En préparation';
      case OrdersFilter.enCoursDeLivraison:
        return 'En cours de livraison';
      case OrdersFilter.livrees:
        return 'Livrées';
      case OrdersFilter.annulees:
        return 'Annulées';
    }
  }

  bool matches(Order order) {
    switch (this) {
      case OrdersFilter.toutes:
        return true;
      case OrdersFilter.enAttente:
        return order.orderStatus == OrderStatus.enAttente;
      case OrdersFilter.confirmees:
        return order.orderStatus == OrderStatus.confirmee;
      case OrdersFilter.enPreparation:
        return order.orderStatus == OrderStatus.enPreparation ||
            order.orderStatus == OrderStatus.preteAEtreRecuperee;
      case OrdersFilter.enCoursDeLivraison:
        return order.orderStatus == OrderStatus.enCoursDeLivraison;
      case OrdersFilter.livrees:
        return order.orderStatus == OrderStatus.livree;
      case OrdersFilter.annulees:
        return order.orderStatus == OrderStatus.annulee;
    }
  }
}

final orderTrackingServiceProvider = Provider<OrderTrackingService>((ref) {
  return InMemoryOrderTrackingService();
});

final apiOrderRepositoryProvider = Provider<ApiOrderRepository>((ref) {
  return ApiOrderRepository(ref.watch(apiClientProvider));
});

final apiPickupRepositoryProvider = Provider<ApiPickupRepository>((ref) {
  return ApiPickupRepository(ref.watch(apiClientProvider));
});

/// Points de retrait issus de `/point-vente/lister`.
final pickupPointsProvider = FutureProvider<List<PickupPoint>>((ref) {
  return ref.watch(apiPickupRepositoryProvider).listActive();
});

final currentDraftOrderProvider = StateProvider<Order?>((ref) => null);

final ordersFilterProvider =
    StateProvider<OrdersFilter>((ref) => OrdersFilter.toutes);

final orderProvider =
    StateNotifierProvider<OrderNotifier, List<Order>>((ref) {
  return OrderNotifier(ref);
});

final filteredOrdersProvider = Provider<List<Order>>((ref) {
  final orders = ref.watch(orderProvider);
  final filter = ref.watch(ordersFilterProvider);
  final list = orders.where(filter.matches).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return list;
});

final orderByIdProvider = Provider.family<Order?, String>((ref, id) {
  final orders = ref.watch(orderProvider);
  for (final order in orders) {
    if (order.id == id) return order;
  }
  final draft = ref.watch(currentDraftOrderProvider);
  return draft?.id == id ? draft : null;
});

/// Événements de suivi : l'historique API est injecté dans le service
/// en mémoire (fusion avec les événements locaux de repli).
final orderTrackingProvider =
    Provider.family<List<OrderTrackingEvent>, String>((ref, orderId) {
  ref.watch(orderProvider);
  return ref.watch(orderTrackingServiceProvider).eventsFor(orderId);
});

class OrderNotifier extends StateNotifier<List<Order>> {
  OrderNotifier(this._ref) : super(const []) {
    _ref.listen<AsyncValue<AuthSession?>>(sessionProvider, (previous, next) {
      next.whenData((_) => _load());
    });
    _load();
  }

  final Ref _ref;
  String? _lastDraftId;
  int _loadToken = 0;

  /// Identifiants (UUID backend) des commandes déjà enregistrées.
  final Set<String> _persisted = {};

  ApiOrderRepository get _repo => _ref.read(apiOrderRepositoryProvider);

  // ---------------------------------------------------------------------------
  // Chargement
  // ---------------------------------------------------------------------------

  Future<void> refresh() => _load();

  Future<void> _load() async {
    final token = ++_loadToken;
    final auth = _ref.read(sessionProvider).valueOrNull;
    if (auth == null) {
      _persisted.clear();
      state = const [];
      return;
    }

    try {
      final orders = await _repo.listForUser(auth.userId);
      if (!mounted || token != _loadToken) return;

      Map<String, List<OrderTrackingEvent>> history = const {};
      try {
        history = await _repo.trackingEventsFor(orders);
      } catch (_) {
        // L'historique est facultatif : on affichera au minimum « enregistrée ».
      }
      if (!mounted || token != _loadToken) return;

      final tracking = _ref.read(orderTrackingServiceProvider);
      final enriched = <Order>[];
      for (final order in orders) {
        final events = history[order.id];
        if (events != null && events.isNotEmpty) {
          tracking.seedEvents(order.id, events);
          enriched.add(order.copyWith(updatedAt: events.last.createdAt));
        } else {
          if (tracking.eventsFor(order.id).isEmpty) {
            tracking.seedEvents(order.id, [
              InMemoryOrderTrackingService.eventForStatus(
                order: order,
                status: order.orderStatus,
                at: order.createdAt,
              ),
            ]);
          }
          enriched.add(order);
        }
      }

      _persisted
        ..clear()
        ..addAll(enriched.map((o) => o.id));
      state = enriched;
    } catch (_) {
      // Conserve l'état courant en cas d'erreur réseau transitoire.
    }
  }

  // ---------------------------------------------------------------------------
  // Brouillon
  // ---------------------------------------------------------------------------

  Order? prepareDraftOrder({PaymentMethodType? paymentMethod}) {
    final session = _ref.read(sessionProvider).valueOrNull;
    if (session == null) return null;

    final cart = _ref.read(cartProvider);
    if (cart.isEmpty) return null;

    for (final item in cart.items) {
      if (!item.product.isAvailable || item.quantity > item.product.stock) {
        return null;
      }
    }

    final checkout = _ref.read(checkoutProvider);
    final totals = _ref.read(checkoutTotalsProvider);
    final pickupPoints =
        _ref.read(pickupPointsProvider).valueOrNull ?? const <PickupPoint>[];
    final pickupMatches =
        pickupPoints.where((p) => p.id == checkout.pickupPointId);
    final pickup = pickupMatches.isEmpty ? null : pickupMatches.first;

    final id = _lastDraftId ?? 'draft-${DateTime.now().millisecondsSinceEpoch}';
    _lastDraftId = id;

    final order = Order(
      id: id,
      reference: checkout.provisionalReference ??
          'MED-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch % 1000000}',
      userId: session.userId,
      items: cart.items
          .map(
            (item) => OrderItem(
              productId: item.product.id,
              productName: item.product.name,
              category: item.product.category,
              unitPrice: item.product.price,
              quantity: item.quantity,
            ),
          )
          .toList(),
      subtotal: totals.subtotal,
      deliveryFee: totals.deliveryFee,
      discount: totals.discount,
      totalAmount: totals.total,
      receptionMode: checkout.receptionMode,
      deliveryAddress: checkout.receptionMode == ReceptionMode.homeDelivery
          ? checkout.deliveryAddress
          : null,
      pickupPointId: checkout.receptionMode == ReceptionMode.pickupPoint
          ? checkout.pickupPointId
          : null,
      pickupPointName: pickup?.name,
      paymentMethod: paymentMethod,
      orderStatus: OrderStatus.enAttente,
      paymentStatus: paymentMethod == PaymentMethodType.cashOnDelivery
          ? PaymentStatus.paiementALaLivraison
          : PaymentStatus.enAttente,
      createdAt: DateTime.now(),
      deliveryInstructions: checkout.deliveryInstructions,
      customerFirstName: checkout.firstName,
      customerLastName: checkout.lastName,
      customerPhone: checkout.phone,
      customerEmail: checkout.email,
    );

    _ref.read(currentDraftOrderProvider.notifier).state = order;
    return order;
  }

  // ---------------------------------------------------------------------------
  // Persistance
  // ---------------------------------------------------------------------------

  /// Enregistre le brouillon via l'API (commande + lignes) et retourne la
  /// commande avec son UUID réel. Ne vide pas le panier. Idempotent si la
  /// commande est déjà enregistrée.
  Future<Order> persistDraft(Order draft) async {
    if (_persisted.contains(draft.id)) {
      return findById(draft.id) ?? draft;
    }

    final created = await _repo.create(draft);
    _persisted.add(created.id);

    await _syncTracking(created, ensure: {created.orderStatus: created.createdAt});

    _ref.read(currentDraftOrderProvider.notifier).state = created;
    state = [created, ...state.where((o) => o.id != created.id)];
    return created;
  }

  /// Confirme la commande : l'enregistre si nécessaire (POST), applique le
  /// statut demandé par [order] (PUT) puis met à jour l'état local, le suivi,
  /// et vide le panier.
  Future<Order> confirmOrder(Order order) async {
    final persisted = _persisted.contains(order.id)
        ? (findById(order.id) ?? order)
        : await persistDraft(order);

    var result = persisted.copyWith(
      paymentMethod: order.paymentMethod,
      paymentStatus: order.paymentStatus,
    );
    final now = DateTime.now();

    if (persisted.orderStatus != order.orderStatus) {
      await _repo.updateStatus(persisted.id, order.orderStatus);
      result = result.copyWith(orderStatus: order.orderStatus, updatedAt: now);
    }

    await _syncTracking(
      result,
      ensure: {
        OrderStatus.enAttente: result.createdAt,
        result.orderStatus: now,
      },
    );

    state = [result, ...state.where((o) => o.id != result.id)];
    _ref.read(currentDraftOrderProvider.notifier).state = result;
    _lastDraftId = null;
    _ref.read(cartProvider.notifier).clear();
    _ref.read(checkoutProvider.notifier).refreshReference();
    return result;
  }

  /// Met à jour localement le moyen / statut de paiement (ex. échec).
  void markPayment(
    String orderId, {
    PaymentMethodType? method,
    required PaymentStatus status,
  }) {
    final order = findById(orderId);
    if (order == null) return;
    final updated = order.copyWith(paymentMethod: method, paymentStatus: status);
    state = [
      for (final item in state)
        if (item.id == orderId) updated else item,
    ];
    final draft = _ref.read(currentDraftOrderProvider);
    if (draft?.id == orderId) {
      _ref.read(currentDraftOrderProvider.notifier).state = updated;
    }
  }

  Future<bool> cancelOrder(String orderId) async {
    final order = findById(orderId);
    if (order == null || !OrderStatusService.canCancel(order)) return false;
    if (!OrderStatusService.canTransition(
      order.orderStatus,
      OrderStatus.annulee,
    )) {
      return false;
    }

    try {
      await _repo.updateStatus(orderId, OrderStatus.annulee);
    } catch (_) {
      return false;
    }

    final now = DateTime.now();
    final updated = order.copyWith(
      orderStatus: OrderStatus.annulee,
      updatedAt: now,
    );
    await _syncTracking(updated, ensure: {OrderStatus.annulee: now});
    state = [
      for (final item in state)
        if (item.id == orderId) updated else item,
    ];
    return true;
  }

  Order? findById(String id) {
    for (final order in state) {
      if (order.id == id) return order;
    }
    final draft = _ref.read(currentDraftOrderProvider);
    if (draft?.id == id) return draft;
    return null;
  }

  // ---------------------------------------------------------------------------
  // Suivi
  // ---------------------------------------------------------------------------

  /// Charge l'historique API ; ajoute des événements locaux uniquement pour
  /// les statuts de [ensure] absents de l'historique.
  Future<void> _syncTracking(
    Order order, {
    Map<OrderStatus, DateTime> ensure = const {},
  }) async {
    final tracking = _ref.read(orderTrackingServiceProvider);
    try {
      final events = await _repo.trackingEvents(
        order.id,
        receptionMode: order.receptionMode,
      );
      if (events.isNotEmpty) tracking.seedEvents(order.id, events);
    } catch (_) {
      // Repli sur les événements locaux ci-dessous.
    }

    for (final entry in ensure.entries) {
      final exists =
          tracking.eventsFor(order.id).any((e) => e.status == entry.key);
      if (!exists) {
        tracking.appendEvent(
          InMemoryOrderTrackingService.eventForStatus(
            order: order,
            status: entry.key,
            at: entry.value,
          ),
        );
      }
    }
  }
}
