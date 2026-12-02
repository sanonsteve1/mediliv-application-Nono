import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:mediliv/features/profile/data/repositories/api_user_repository.dart';

/// Profil affiché dans l'UI (JWT + fiche `/utilisateur`).
class UserSession {
  const UserSession({
    this.userId = '',
    this.firstName = '',
    this.lastName = '',
    this.phone = '',
    this.email = '',
    this.photo,
    this.unreadNotifications = 0,
  });

  final String userId;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String? photo;
  final int unreadNotifications;

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? 'Client Mediliv' : name;
  }

  String get initials {
    final a = firstName.isNotEmpty ? firstName[0] : '';
    final b = lastName.isNotEmpty ? lastName[0] : '';
    final value = '$a$b'.toUpperCase();
    return value.isEmpty ? 'M' : value;
  }
}

final apiUserRepositoryProvider = Provider<ApiUserRepository>((ref) {
  return ApiUserRepository(ref.watch(apiClientProvider));
});

class UserSessionNotifier extends StateNotifier<UserSession> {
  UserSessionNotifier(this._ref) : super(const UserSession()) {
    _bootstrap();
    _ref.listen<AsyncValue<AuthSession?>>(sessionProvider, (previous, next) {
      if (next.isLoading) return;
      _bootstrap();
    });
    _ref.listen<int>(unreadNotificationsCountProvider, (previous, next) {
      setUnread(next);
    });
  }

  final Ref _ref;
  int _generation = 0;

  Future<void> _bootstrap() async {
    final generation = ++_generation;
    final auth = _ref.read(sessionProvider).valueOrNull;
    if (generation != _generation) return;
    final unread = _ref.read(unreadNotificationsCountProvider);
    if (auth == null) {
      state = const UserSession();
      return;
    }

    final sameUser = state.userId == auth.userId;
    state = UserSession(
      userId: auth.userId,
      firstName: auth.displayFirstName,
      lastName: auth.displayLastName,
      phone: auth.telephone,
      email: sameUser ? state.email : '',
      photo: sameUser ? state.photo : null,
      unreadNotifications: unread,
    );

    try {
      final profile =
          await _ref.read(apiUserRepositoryProvider).getById(auth.userId);
      if (generation != _generation || profile == null) return;
      state = UserSession(
        userId: profile.id,
        firstName: profile.firstName,
        lastName: profile.lastName,
        phone: profile.phone,
        email: profile.email,
        photo: profile.photo,
        unreadNotifications: unread,
      );
    } catch (_) {
      // Garde les infos JWT si la fiche utilisateur est indisponible.
    }
  }

  Future<void> refresh() => _bootstrap();

  void applyAuth(AuthSession? auth, {int unread = 0}) {
    if (auth == null) {
      state = const UserSession();
      return;
    }
    state = UserSession(
      userId: auth.userId,
      firstName: auth.displayFirstName,
      lastName: auth.displayLastName,
      phone: auth.telephone,
      email: state.email,
      photo: state.photo,
      unreadNotifications: unread,
    );
  }

  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    String? email,
    String? photo,
  }) async {
    final id = state.userId;
    if (id.isEmpty) {
      throw StateError('Session expirée. Reconnectez-vous.');
    }
    final profile = await _ref.read(apiUserRepositoryProvider).update(
          userId: id,
          firstName: firstName,
          lastName: lastName,
          phone: phone,
          email: email,
          photo: photo,
        );
    state = UserSession(
      userId: profile.id,
      firstName: profile.firstName,
      lastName: profile.lastName,
      phone: profile.phone,
      email: profile.email,
      photo: profile.photo ?? photo ?? state.photo,
      unreadNotifications: state.unreadNotifications,
    );
  }

  void setUnread(int count) {
    state = UserSession(
      userId: state.userId,
      firstName: state.firstName,
      lastName: state.lastName,
      phone: state.phone,
      email: state.email,
      photo: state.photo,
      unreadNotifications: count,
    );
  }
}

final userSessionNotifierProvider =
    StateNotifierProvider<UserSessionNotifier, UserSession>((ref) {
  return UserSessionNotifier(ref);
});

final userSessionProvider = Provider<UserSession>((ref) {
  return ref.watch(userSessionNotifierProvider);
});
