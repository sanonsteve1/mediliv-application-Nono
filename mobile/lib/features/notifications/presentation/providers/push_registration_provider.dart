import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/core/router/root_navigator_key.dart';
import 'package:mediliv/features/notifications/presentation/providers/notifications_provider.dart';

final pushRegistrationProvider = Provider<void>((ref) {
  final registration = _PushRegistration(ref);
  ref.onDispose(registration.dispose);
  ref.listen<AsyncValue<AuthSession?>>(sessionProvider, (previous, next) {
    next.whenData((auth) {
      if (auth != null) registration.sync(auth.userId);
    });
  });
  final current = ref.read(sessionProvider).valueOrNull;
  if (current != null) {
    registration.sync(current.userId);
  }
});

class _PushRegistration {
  _PushRegistration(this._ref);

  final Ref _ref;
  String? _userId;
  bool _listenersReady = false;
  StreamSubscription<String>? _refreshSub;
  StreamSubscription<RemoteMessage>? _messageSub;

  Future<void> sync(String userId) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    _userId = userId;
    _ensureListeners();
    try {
      await FirebaseMessaging.instance.requestPermission();
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) return;
      await _send(userId, token);
    } catch (e) {
      debugPrint('Jeton FCM non enregistré : $e');
    }
  }

  void _ensureListeners() {
    if (_listenersReady) return;
    _listenersReady = true;
    _refreshSub = FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      final userId = _userId;
      if (userId != null) {
        _send(userId, token);
      }
    });
    _messageSub = FirebaseMessaging.onMessage.listen((message) {
      _ref.read(notificationsProvider.notifier).refresh();
      final context = rootNavigatorKey.currentContext;
      final title = message.notification?.title;
      final body = message.notification?.body;
      if (context == null || title == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(body == null ? title : '$title - $body')),
      );
    });
  }

  Future<void> _send(String userId, String token) async {
    await _ref.read(apiClientProvider).post(
      '/appareil-utilisateur/enregistrer',
      body: {
        'idUtilisateur': userId,
        'jetonNotification': token,
        'typeAppareil': 'ANDROID',
        'estActif': true,
      },
    );
  }

  void dispose() {
    _refreshSub?.cancel();
    _messageSub?.cancel();
  }
}
