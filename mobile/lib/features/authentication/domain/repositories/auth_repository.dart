/// Contrat d'authentification (prêt pour une API Spring Boot ultérieure).
abstract class AuthRepository {
  Future<AuthResult> login({
    required String phone,
    required String password,
  });

  Future<AuthResult> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String password,
  });
}

class AuthResult {
  const AuthResult({
    required this.success,
    this.message,
    this.token,
  });

  final bool success;
  final String? message;
  final String? token;
}
