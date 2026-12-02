import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/features/notifications/data/repositories/api_notification_repository.dart';
import 'package:mediliv/features/notifications/domain/models/app_notification.dart';

final apiNotificationRepositoryProvider =
    Provider<ApiNotificationRepository>((ref) {
  return ApiNotificationRepository(ref.watch(apiClientProvider));
});

class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  NotificationsNotifier(this._ref) : super(const []) {
    _load();
    _ref.listen<AsyncValue<AuthSession?>>(sessionProvider, (previous, next) {
      next.whenData((_) => _load());
    });
  }

  final Ref _ref;

  Future<void> _load() async {
    final auth = _ref.read(sessionProvider).valueOrNull;
    if (auth == null) {
      state = const [];
      return;
    }
    try {
      state = await _ref
          .read(apiNotificationRepositoryProvider)
          .listForUser(auth.userId);
    } catch (_) {
      state = const [];
    }
  }

  int get unreadCount => state.where((n) => !n.isRead).length;

  Future<void> refresh() => _load();

  Future<void> markRead(String id) async {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isRead: true) else n,
    ];
    try {
      await _ref.read(apiNotificationRepositoryProvider).markRead(id);
    } catch (_) {
      await _load();
    }
  }

  Future<void> markAllRead() async {
    final unread = state.where((n) => !n.isRead).map((n) => n.id).toList();
    state = [for (final n in state) n.copyWith(isRead: true)];
    try {
      final repo = _ref.read(apiNotificationRepositoryProvider);
      for (final id in unread) {
        await repo.markRead(id);
      }
    } catch (_) {
      await _load();
    }
  }

  Future<void> remove(String id) async {
    final previous = state;
    state = state.where((n) => n.id != id).toList();
    try {
      await _ref.read(apiNotificationRepositoryProvider).remove(id);
    } catch (_) {
      state = previous;
    }
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotification>>(
  (ref) => NotificationsNotifier(ref),
);

final unreadNotificationsCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).where((n) => !n.isRead).length;
});
