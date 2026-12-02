import 'dart:convert';

import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/order/data/order_api_codes.dart';
import 'package:mediliv/features/order/domain/models/delivery_address.dart';
import 'package:mediliv/features/order/domain/models/order.dart';
import 'package:mediliv/features/order/domain/models/order_item.dart';
import 'package:mediliv/features/order/domain/models/order_status.dart';
import 'package:mediliv/features/order/domain/models/order_tracking_event.dart';
import 'package:mediliv/features/order/domain/models/payment_method.dart';
import 'package:mediliv/features/order/domain/models/payment_status.dart';
import 'package:mediliv/features/order/domain/models/reception_mode.dart';
import 'package:mediliv/features/order/domain/services/order_status_service.dart';

/// Accès aux commandes via l'API Spring Boot (`/commande`, `/ligne-commande`,
/// `/historique-statut-commande`, `/paiement`, `/point-vente`).
class ApiOrderRepository {
  ApiOrderRepository(this._api);

  final ApiClient _api;

  // ---------------------------------------------------------------------------
  // Lecture
  // ---------------------------------------------------------------------------

  Future<List<Order>> listForUser(String userId) async {
    final results = await Future.wait<dynamic>([
      _api.get('/commande/lister'),
      _api.get('/ligne-commande/lister'),
    ]);

    final commandes = _maps(results[0])
        .where((json) => json['idUtilisateur']?.toString() == userId)
        .toList();
    if (commandes.isEmpty) return const [];

    final lignesByOrder = <String, List<OrderItem>>{};
    for (final ligne in _maps(results[1])) {
      final orderId = ligne['idCommande']?.toString();
      if (orderId == null) continue;
      lignesByOrder.putIfAbsent(orderId, () => []).add(_mapLigne(ligne));
    }

    // Données complémentaires : on n'échoue pas la liste si elles manquent.
    final extras = await Future.wait<List<Map<String, dynamic>>>([
      _safeList('/paiement/lister'),
      _safeList('/point-vente/lister'),
      _safeList('/adresse-utilisateur/lister'),
    ]);
    final paymentsByOrder = _latestPaymentByOrder(extras[0]);
    final pointNames = {
      for (final p in extras[1])
        if (p['idPointVente'] != null)
          p['idPointVente'].toString(): (p['nom'] ?? '').toString(),
    };
    final addressesById = {
      for (final a in extras[2])
        if (a['idAdresse'] != null) a['idAdresse'].toString(): a,
    };

    return commandes.map((json) {
      final id = json['idCommande']?.toString() ?? '';
      final payment = paymentsByOrder[id];
      final pointId = json['idPointVente']?.toString();
      final addressId = json['idAdresse']?.toString();
      return _mapCommande(
        json,
        items: lignesByOrder[id] ?? const [],
        pickupPointName: pointId == null ? null : pointNames[pointId],
        paymentMethod: PaymentMethodApi.fromApi(payment?['modePaiement']?.toString()),
        paymentStatus: payment == null
            ? PaymentStatus.enAttente
            : PaymentStatusApi.fromApi(payment['statut']?.toString()),
        savedAddress: addressId == null ? null : addressesById[addressId],
      );
    }).toList();
  }

  /// Chronologie d'une commande depuis `/historique-statut-commande/lister`.
  Future<List<OrderTrackingEvent>> trackingEvents(
    String orderId, {
    ReceptionMode receptionMode = ReceptionMode.homeDelivery,
  }) async {
    final data = await _api.get('/historique-statut-commande/lister');
    final grouped = _groupHistory(_maps(data), {orderId: receptionMode});
    return grouped[orderId] ?? const [];
  }

  /// Chronologies de plusieurs commandes en un seul appel.
  Future<Map<String, List<OrderTrackingEvent>>> trackingEventsFor(
    List<Order> orders,
  ) async {
    if (orders.isEmpty) return const {};
    final data = await _api.get('/historique-statut-commande/lister');
    return _groupHistory(
      _maps(data),
      {for (final o in orders) o.id: o.receptionMode},
    );
  }

  // ---------------------------------------------------------------------------
  // Écriture
  // ---------------------------------------------------------------------------

  /// Enregistre la commande puis chacune de ses lignes. Retourne la commande
  /// avec son identifiant réel (UUID).
  Future<Order> create(Order order) async {
    final body = <String, dynamic>{
      'numeroCommande': order.reference,
      'idUtilisateur': order.userId,
      'idAdresse': null,
      'idPointVente': order.receptionMode == ReceptionMode.pickupPoint &&
              isUuid(order.pickupPointId)
          ? order.pickupPointId
          : null,
      'sousTotal': toApiAmount(order.subtotal),
      'montantReduction': toApiAmount(order.discount),
      'fraisLivraison': toApiAmount(order.deliveryFee),
      'montantTotal': toApiAmount(order.totalAmount),
      'modeReception': order.receptionMode.apiCode,
      'statutCommande': order.orderStatus.apiCode,
      'commentaire': _encodeComment(order),
    };

    final created = await _api.post('/commande/enregistrer', body: body);
    if (created is! Map<String, dynamic>) {
      throw StateError('Réponse commande invalide.');
    }
    final orderId = created['idCommande']?.toString();
    if (orderId == null || orderId.isEmpty) {
      throw StateError('Identifiant de commande manquant.');
    }

    try {
      for (final item in order.items) {
        await _api.post(
          '/ligne-commande/enregistrer',
          body: {
            'idCommande': orderId,
            // La FK produit exige un UUID ; la désignation est toujours envoyée.
            if (isUuid(item.productId)) 'idProduit': item.productId,
            'designationProduit': item.productName,
            'quantite': item.quantity,
            'prixUnitaire': toApiAmount(item.unitPrice),
            'montantLigne': toApiAmount(item.totalPrice),
          },
        );
      }
    } catch (_) {
      // Évite une commande vide orpheline si une ligne échoue.
      try {
        await _api.delete('/commande/supprimer/$orderId');
      } catch (_) {}
      rethrow;
    }

    return _mapCommande(
      created,
      items: order.items,
      pickupPointName: order.pickupPointName,
      paymentMethod: order.paymentMethod,
      paymentStatus: order.paymentStatus,
    );
  }

  /// Met à jour le statut (PUT `/commande/modifier`) en repartant des champs
  /// existants de la commande.
  Future<OrderStatus> updateStatus(String orderId, OrderStatus statut) async {
    final existing = await _api.get('/commande/rechercher/$orderId');
    if (existing is! Map<String, dynamic>) {
      throw StateError('Commande introuvable.');
    }
    final body = <String, dynamic>{
      'idCommande': orderId,
      'numeroCommande': existing['numeroCommande'],
      'idUtilisateur': existing['idUtilisateur'],
      'idAdresse': existing['idAdresse'],
      'idPointVente': existing['idPointVente'],
      'sousTotal': existing['sousTotal'],
      'montantReduction': existing['montantReduction'],
      'fraisLivraison': existing['fraisLivraison'],
      'montantTotal': existing['montantTotal'],
      'modeReception': existing['modeReception'],
      'commentaire': existing['commentaire'],
      'statutCommande': statut.apiCode,
    };
    final updated = await _api.put('/commande/modifier', body: body);
    if (updated is Map<String, dynamic>) {
      return OrderStatusApi.fromApi(updated['statutCommande']?.toString());
    }
    return statut;
  }

  // ---------------------------------------------------------------------------
  // Mapping
  // ---------------------------------------------------------------------------

  Order _mapCommande(
    Map<String, dynamic> json, {
    required List<OrderItem> items,
    String? pickupPointName,
    PaymentMethodType? paymentMethod,
    required PaymentStatus paymentStatus,
    Map<String, dynamic>? savedAddress,
  }) {
    final mode = ReceptionModeApi.fromApi(json['modeReception']?.toString());
    final meta = _decodeComment(json['commentaire']?.toString());
    final client = meta.client;

    DeliveryAddress? address;
    if (mode == ReceptionMode.homeDelivery) {
      address = meta.address;
      if (address == null && savedAddress != null) {
        address = DeliveryAddress(
          city: (savedAddress['ville'] ?? '').toString(),
          district:
              (savedAddress['quartier'] ?? savedAddress['commune'] ?? '').toString(),
          street: (savedAddress['rue'] ?? '').toString(),
          landmark: (savedAddress['indication'] ?? '').toString(),
          phoneNumber: (savedAddress['telephone'] ?? '').toString(),
        );
      }
    }

    final createdAt = _parseDate(json['dateCommande']) ?? DateTime.now();

    return Order(
      id: json['idCommande']?.toString() ?? '',
      reference: (json['numeroCommande'] ?? '').toString(),
      userId: json['idUtilisateur']?.toString() ?? '',
      items: items,
      subtotal: fromApiAmount(json['sousTotal']),
      deliveryFee: fromApiAmount(json['fraisLivraison']),
      discount: fromApiAmount(json['montantReduction']),
      totalAmount: fromApiAmount(json['montantTotal']),
      receptionMode: mode,
      deliveryAddress: address,
      pickupPointId: json['idPointVente']?.toString(),
      pickupPointName: pickupPointName,
      paymentMethod: paymentMethod,
      orderStatus: OrderStatusApi.fromApi(json['statutCommande']?.toString()),
      paymentStatus: paymentStatus,
      createdAt: createdAt,
      updatedAt: createdAt,
      deliveryInstructions: meta.instructions,
      customerFirstName: client['prenom'],
      customerLastName: client['nom'],
      customerPhone: client['telephone'],
      customerEmail: client['email'],
    );
  }

  OrderItem _mapLigne(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['idProduit']?.toString() ?? '',
      productName: (json['designationProduit'] ?? '').toString(),
      category: 'all',
      unitPrice: fromApiAmount(json['prixUnitaire']),
      quantity: (json['quantite'] is num) ? (json['quantite'] as num).toInt() : 1,
    );
  }

  Map<String, List<OrderTrackingEvent>> _groupHistory(
    List<Map<String, dynamic>> history,
    Map<String, ReceptionMode> modes,
  ) {
    final result = <String, List<OrderTrackingEvent>>{};
    for (final json in history) {
      final orderId = json['idCommande']?.toString();
      if (orderId == null || !modes.containsKey(orderId)) continue;
      final status = OrderStatusApi.tryFromApi(json['nouveauStatut']?.toString());
      if (status == null) continue;
      final mode = modes[orderId]!;
      result.putIfAbsent(orderId, () => []).add(
            OrderTrackingEvent(
              id: 'hist-${json['idHistorique'] ?? '$orderId-${status.name}'}',
              orderId: orderId,
              status: status,
              title: OrderStatusService.timelineTitle(status, mode),
              description: OrderStatusService.timelineDescription(status, mode),
              createdAt: _parseDate(json['dateChangement']) ?? DateTime.now(),
            ),
          );
    }
    for (final list in result.values) {
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }
    return result;
  }

  Map<String, Map<String, dynamic>> _latestPaymentByOrder(
    List<Map<String, dynamic>> payments,
  ) {
    final latest = <String, Map<String, dynamic>>{};
    for (final p in payments) {
      final orderId = p['idCommande']?.toString();
      if (orderId == null) continue;
      final current = latest[orderId];
      if (current == null) {
        latest[orderId] = p;
        continue;
      }
      final a = _parseDate(current['dateCreation']);
      final b = _parseDate(p['dateCreation']);
      if (a == null || (b != null && !b.isBefore(a))) {
        latest[orderId] = p;
      }
    }
    return latest;
  }

  // ---------------------------------------------------------------------------
  // Commentaire : instructions + coordonnées client/livraison (le backend n'a
  // pas de champs dédiés, `idAdresse` n'est renseigné que pour une adresse
  // enregistrée).
  // ---------------------------------------------------------------------------

  String? _encodeComment(Order order) {
    final address = order.deliveryAddress;
    final payload = <String, dynamic>{
      'mediliv': 1,
      if ((order.deliveryInstructions ?? '').trim().isNotEmpty)
        'instructions': order.deliveryInstructions!.trim(),
      'client': {
        'prenom': order.customerFirstName,
        'nom': order.customerLastName,
        'telephone': order.customerPhone,
        'email': order.customerEmail,
      },
      if (address != null && order.receptionMode == ReceptionMode.homeDelivery)
        'livraison': {
          'ville': address.city,
          'quartier': address.district,
          'rue': address.street,
          'repere': address.landmark,
          'telephone': address.phoneNumber,
          if (address.latitude != null) 'latitude': address.latitude,
          if (address.longitude != null) 'longitude': address.longitude,
        },
    };
    return jsonEncode(payload);
  }

  _CommentMeta _decodeComment(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const _CommentMeta();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic> && decoded['mediliv'] != null) {
        final client = <String, String?>{};
        final c = decoded['client'];
        if (c is Map) {
          for (final key in const ['prenom', 'nom', 'telephone', 'email']) {
            final v = c[key]?.toString();
            client[key] = (v == null || v.isEmpty) ? null : v;
          }
        }
        DeliveryAddress? address;
        final l = decoded['livraison'];
        if (l is Map) {
          address = DeliveryAddress(
            city: (l['ville'] ?? '').toString(),
            district: (l['quartier'] ?? '').toString(),
            street: (l['rue'] ?? '').toString(),
            landmark: (l['repere'] ?? '').toString(),
            phoneNumber: (l['telephone'] ?? '').toString(),
            latitude: double.tryParse(l['latitude']?.toString() ?? ''),
            longitude: double.tryParse(l['longitude']?.toString() ?? ''),
          );
        }
        return _CommentMeta(
          instructions: decoded['instructions']?.toString(),
          client: client,
          address: address,
        );
      }
    } catch (_) {
      // commentaire en texte libre
    }
    return _CommentMeta(instructions: raw);
  }

  // ---------------------------------------------------------------------------
  // Utilitaires
  // ---------------------------------------------------------------------------

  List<Map<String, dynamic>> _maps(dynamic data) {
    if (data is! List) return const [];
    return data.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> _safeList(String path) async {
    try {
      return _maps(await _api.get(path));
    } catch (_) {
      return const [];
    }
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    final raw = value.toString();
    // Dart n'accepte que 6 décimales maximum sur les secondes.
    final trimmed = raw.replaceFirstMapped(
      RegExp(r'(\.\d{6})\d+'),
      (m) => m.group(1)!,
    );
    return DateTime.tryParse(trimmed)?.toLocal();
  }
}

class _CommentMeta {
  const _CommentMeta({
    this.instructions,
    this.client = const {},
    this.address,
  });

  final String? instructions;
  final Map<String, String?> client;
  final DeliveryAddress? address;
}
