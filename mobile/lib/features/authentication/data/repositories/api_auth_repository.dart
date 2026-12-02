import 'package:mediliv/core/network/user_facing_message.dart';
import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/core/network/api_exception.dart';
import 'package:mediliv/core/network/token_storage.dart';
import 'package:mediliv/features/authentication/domain/repositories/auth_repository.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  })  : _api = apiClient,
        _tokenStorage = tokenStorage;

  final ApiClient _api;
  final TokenStorage _tokenStorage;

  @override
  Future<AuthResult> login({
    required String phone,
    required String password,
  }) async {
    try {
      final data = await _api.post(
        '/securite/auth',
        auth: false,
        body: {
          'telephone': _normalizePhone(phone),
          'motDePasse': password,
        },
      );

      final token =
          (data is Map<String, dynamic>) ? data['token'] as String? : null;
      if (token == null || token.isEmpty) {
        return const AuthResult(
          success: false,
          message: 'Réponse d\'authentification invalide.',
        );
      }

      await _tokenStorage.save(token);
      return AuthResult(
        success: true,
        message: 'Connexion réussie.',
        token: token,
      );
    } on ApiException catch (e) {
      return AuthResult(success: false, message: e.message);
    } catch (e) {
      return AuthResult(
        success: false,
        message: userFacingMessage(
          e,
          fallback: 'Impossible de joindre Mediliv. Vérifiez votre connexion.',
        ),
      );
    }
  }

  @override
  Future<AuthResult> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String password,
  }) async {
    try {
      await _api.post(
        '/securite/inscription',
        auth: false,
        body: {
          'prenom': firstName.trim(),
          'nom': lastName.trim(),
          'telephone': _normalizePhone(phone),
          'motDePasse': password,
          'statut': 'ACTIF',
        },
      );

      return login(phone: phone, password: password);
    } on ApiException catch (e) {
      return AuthResult(success: false, message: e.message);
    } catch (e) {
      return AuthResult(
        success: false,
        message: userFacingMessage(
          e,
          fallback: 'Impossible de créer le compte. Vérifiez votre connexion.',
        ),
      );
    }
  }

  Future<void> logout() => _tokenStorage.clear();

  String _normalizePhone(String phone) {
    final compact = phone.replaceAll(RegExp(r'[\s-]'), '');
    if (compact.startsWith('+226')) return compact.substring(4);
    if (compact.startsWith('226') && compact.length == 11) {
      return compact.substring(3);
    }
    return compact;
  }
}
