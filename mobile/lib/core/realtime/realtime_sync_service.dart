import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/auth/app_roles.dart';
import 'package:mediliv/core/config/api_config.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/features/admin/presentation/providers/admin_providers.dart';
import 'package:mediliv/features/appointments/presentation/providers/appointments_provider.dart';
import 'package:mediliv/features/courier/presentation/providers/courier_provider.dart';
import 'package:mediliv/features/home/presentation/providers/home_provider.dart';
import 'package:mediliv/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:mediliv/features/order/presentation/providers/order_provider.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

class RealtimeSyncService {
  RealtimeSyncService(this._ref);

  final Ref _ref;
  StompClient? _client;
  String? _sessionKey;

  Future<void> onSession(AuthSession? session) async {
    if (session == null) {
      await _disconnect();
      return;
    }
    final token = await _ref.read(tokenStorageProvider).read();
    if (token == null || token.isEmpty) {
      await _disconnect();
      return;
    }
    final key = '${session.userId}:${session.telephone}';
    if (_sessionKey == key && _client?.connected == true) {
      return;
    }
    _sessionKey = key;
    await _disconnect();
    _connect(token, session);
  }

  Future<void> dispose() => _disconnect();

  void _connect(String token, AuthSession session) {
    final bearer = token.startsWith('Bearer ') ? token : 'Bearer $token';
    final headers = {'Authorization': bearer};

    _client = StompClient(
      config: StompConfig(
        url: ApiConfig.syncWebSocketUrl,
        onConnect: (frame) => _onConnected(session),
        onWebSocketError: (error) =>
            debugPrint('WebSocket Mediliv: $error'),
        onStompError: (frame) =>
            debugPrint('STOMP Mediliv: ${frame.body}'),
        onDisconnect: (_) => debugPrint('Sync temps réel déconnectée'),
        stompConnectHeaders: headers,
        webSocketConnectHeaders: headers,
        reconnectDelay: const Duration(seconds: 4),
        heartbeatIncoming: const Duration(seconds: 20),
        heartbeatOutgoing: const Duration(seconds: 20),
      ),
    );
    _client!.activate();
  }

  void _onConnected(AuthSession session) {
    final client = _client;
    if (client == null) {
      return;
    }
    client.subscribe(
      destination: '/topic/user/${session.userId}',
      callback: _onMessage,
    );
    if (session.isEmploye || session.hasRole(AppRoles.admin)) {
      client.subscribe(
        destination: '/topic/employe',
        callback: _onMessage,
      );
    }
    if (session.hasRole(AppRoles.admin)) {
      client.subscribe(
        destination: '/topic/admin',
        callback: _onMessage,
      );
    }
  }

  void _onMessage(StompFrame frame) {
    final body = frame.body;
    if (body == null || body.isEmpty) {
      return;
    }
    try {
      final map = jsonDecode(body) as Map<String, dynamic>;
      final type = map['type']?.toString() ?? '';
      _dispatch(type);
    } catch (e) {
      debugPrint('Événement temps réel invalide: $e');
    }
  }

  void _dispatch(String type) {
    switch (type) {
      case 'NOTIFICATIONS':
        _ref.read(notificationsProvider.notifier).refresh();
        break;
      case 'ORDERS':
        _ref.read(orderProvider.notifier).refresh();
        break;
      case 'COURIER_TOURS':
        _ref.read(courierToursProvider.notifier).refresh();
        break;
      case 'APPOINTMENTS':
        _ref.read(appointmentsProvider.notifier).refresh();
        break;
      case 'ADMIN_SYNC':
        // Sans effet hors de l'espace admin : aucune liste n'y est écoutée.
        _ref.invalidate(adminFetchProvider);
        break;
      case 'SYNC_ALL':
        _refreshAll();
        break;
      default:
        _refreshAll();
    }
  }

  void _refreshAll() {
    _ref.read(notificationsProvider.notifier).refresh();
    _ref.read(orderProvider.notifier).refresh();
    _ref.read(appointmentsProvider.notifier).refresh();
    _ref.read(courierToursProvider.notifier).refresh();
    _ref.read(userSessionNotifierProvider.notifier).refresh();
    _ref.invalidate(adminFetchProvider);
  }

  Future<void> _disconnect() async {
    _sessionKey = null;
    final client = _client;
    _client = null;
    client?.deactivate();
  }
}