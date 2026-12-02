import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/auth/app_roles.dart';
import 'package:mediliv/core/network/network_providers.dart';

/// Session issue du JWT (source de vérité auth).
class AuthSession {
  const AuthSession({
    required this.userId,
    required this.telephone,
    this.nom,
    this.prenom,
    this.roles = const [],
  });

  final String userId;
  final String telephone;
  final String? nom;
  final String? prenom;
  final List<String> roles;

  String get displayFirstName => (prenom ?? '').trim();
  String get displayLastName => (nom ?? '').trim();

  bool hasRole(String role) => roles.contains(role.toUpperCase());

  bool get isClient => hasRole(AppRoles.client);
  bool get isEmploye => hasRole(AppRoles.employe);
  bool get isAdmin => hasRole(AppRoles.admin);

  /// Espace de pilotage (commandes, paiements, pharmacies).
  bool get usesAdminShell => isAdmin;

  /// Livreur / personnel sans espace client (ex. Salif, rôle EMPLOYE seul).
  bool get usesCourierShell => isEmploye && !isClient && !isAdmin;

  /// Accès aux tournées (personnel ou admin).
  bool get showCourierTools =>
      isEmploye || hasRole(AppRoles.admin);
}

/// Vrai quand le jeton a dépassé sa date d'expiration (`exp`, en secondes).
bool _expire(dynamic exp) {
  if (exp is! num) return false;
  final fin = DateTime.fromMillisecondsSinceEpoch(
    (exp * 1000).round(),
    isUtc: true,
  );
  return DateTime.now().toUtc().isAfter(fin);
}

final sessionProvider = FutureProvider<AuthSession?>((ref) async {
  final token = await ref.watch(tokenStorageProvider).read();
  if (token == null || token.isEmpty) return null;

  final raw = token.startsWith('Bearer ') ? token.substring(7) : token;
  final parts = raw.split('.');
  if (parts.length < 2) return null;

  try {
    final normalized = base64Url.normalize(parts[1]);
    final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)))
        as Map<String, dynamic>;
    if (_expire(payload['exp'])) {
      await ref.read(tokenStorageProvider).clear();
      return null;
    }
    final id = payload['id']?.toString();
    final telephone = payload['telephone']?.toString();
    if (id == null || telephone == null) return null;
    return AuthSession(
      userId: id,
      telephone: telephone,
      nom: payload['nom']?.toString(),
      prenom: payload['prenom']?.toString(),
      roles: AppRoles.parseRoles(payload['roles']),
    );
  } catch (_) {
    return null;
  }
});

final usesCourierShellProvider = Provider<bool>((ref) {
  return ref.watch(sessionProvider).valueOrNull?.usesCourierShell ?? false;
});

final usesAdminShellProvider = Provider<bool>((ref) {
  return ref.watch(sessionProvider).valueOrNull?.usesAdminShell ?? false;
});
