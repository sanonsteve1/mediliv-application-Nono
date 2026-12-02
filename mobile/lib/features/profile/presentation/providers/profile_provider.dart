import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/features/profile/data/repositories/api_address_repository.dart';
import 'package:mediliv/features/profile/domain/models/user_address.dart';

final apiAddressRepositoryProvider = Provider<ApiAddressRepository>((ref) {
  return ApiAddressRepository(ref.watch(apiClientProvider));
});

class AddressesNotifier extends StateNotifier<List<UserAddress>> {
  AddressesNotifier(this._ref) : super(const []) {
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
          .read(apiAddressRepositoryProvider)
          .listForUser(auth.userId);
    } catch (_) {
      state = const [];
    }
  }

  Future<void> refresh() => _load();

  Future<void> add(UserAddress address) async {
    final auth = _ref.read(sessionProvider).valueOrNull;
    if (auth == null) {
      throw StateError('Session expirée. Reconnectez-vous.');
    }
    final repo = _ref.read(apiAddressRepositoryProvider);
    final created = await repo.create(
      UserAddress(
        id: '',
        userId: auth.userId,
        label: address.label,
        city: address.city,
        district: address.district,
        street: address.street,
        landmark: address.landmark,
        phoneNumber: address.phoneNumber,
        isDefault: address.isDefault || state.isEmpty,
      ),
    );
    if (created.isDefault) {
      await _unsetOthersDefault(created.id);
    }
    await _load();
  }

  Future<void> update(UserAddress address) async {
    final auth = _ref.read(sessionProvider).valueOrNull;
    if (auth == null) {
      throw StateError('Session expirée. Reconnectez-vous.');
    }
    final repo = _ref.read(apiAddressRepositoryProvider);
    final updated = await repo.update(
      UserAddress(
        id: address.id,
        userId: auth.userId,
        label: address.label,
        city: address.city,
        district: address.district,
        street: address.street,
        landmark: address.landmark,
        phoneNumber: address.phoneNumber,
        isDefault: address.isDefault,
      ),
    );
    if (updated.isDefault) {
      await _unsetOthersDefault(updated.id);
    }
    await _load();
  }

  Future<void> remove(String id) async {
    await _ref.read(apiAddressRepositoryProvider).delete(id);
    await _load();
  }

  Future<void> setDefault(String id) async {
    final current = state.where((a) => a.id == id).firstOrNull;
    if (current == null) return;
    await update(current.copyWith(isDefault: true));
  }

  Future<void> _unsetOthersDefault(String keepId) async {
    final repo = _ref.read(apiAddressRepositoryProvider);
    for (final a in state.where((a) => a.id != keepId && a.isDefault)) {
      await repo.update(a.copyWith(isDefault: false));
    }
  }
}

final addressesProvider =
    StateNotifierProvider<AddressesNotifier, List<UserAddress>>(
  (ref) => AddressesNotifier(ref),
);

class NotificationSettings {
  const NotificationSettings({
    this.orders = true,
    this.appointments = true,
    this.payments = true,
    this.general = true,
    this.geolocationAllowed = false,
  });

  final bool orders;
  final bool appointments;
  final bool payments;
  final bool general;
  final bool geolocationAllowed;

  NotificationSettings copyWith({
    bool? orders,
    bool? appointments,
    bool? payments,
    bool? general,
    bool? geolocationAllowed,
  }) {
    return NotificationSettings(
      orders: orders ?? this.orders,
      appointments: appointments ?? this.appointments,
      payments: payments ?? this.payments,
      general: general ?? this.general,
      geolocationAllowed: geolocationAllowed ?? this.geolocationAllowed,
    );
  }
}

final notificationSettingsProvider =
    StateProvider<NotificationSettings>((ref) => const NotificationSettings());
