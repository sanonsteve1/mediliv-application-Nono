import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/features/authentication/data/repositories/api_auth_repository.dart';
import 'package:mediliv/features/authentication/domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return ApiAuthRepository(
    apiClient: ref.watch(apiClientProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});

enum AuthStatus { idle, loading, success, error }

class AuthUiState {
  const AuthUiState({
    this.status = AuthStatus.idle,
    this.message,
  });

  final AuthStatus status;
  final String? message;

  bool get isLoading => status == AuthStatus.loading;

  AuthUiState copyWith({
    AuthStatus? status,
    String? message,
  }) {
    return AuthUiState(
      status: status ?? this.status,
      message: message,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthUiState> {
  AuthNotifier(this._ref, this._repository) : super(const AuthUiState());

  final Ref _ref;
  final AuthRepository _repository;

  Future<void> _reloadSession() async {
    _ref.invalidate(sessionProvider);
    await _ref.read(sessionProvider.future);
  }

  Future<bool> login({
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, message: null);
    final result = await _repository.login(phone: phone, password: password);
    if (result.success) {
      await _reloadSession();
    }
    state = state.copyWith(
      status: result.success ? AuthStatus.success : AuthStatus.error,
      message: result.message,
    );
    return result.success;
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, message: null);
    final result = await _repository.register(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      password: password,
    );
    if (result.success) {
      await _reloadSession();
    }
    state = state.copyWith(
      status: result.success ? AuthStatus.success : AuthStatus.error,
      message: result.message,
    );
    return result.success;
  }

  Future<void> logout() async {
    final repo = _repository;
    if (repo is ApiAuthRepository) {
      await repo.logout();
    }
    await _reloadSession();
    state = const AuthUiState();
  }

  void reset() {
    state = const AuthUiState();
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthUiState>((ref) {
  return AuthNotifier(ref, ref.watch(authRepositoryProvider));
});
