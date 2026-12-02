/// Rôles alignés sur la table `role` du backend.
class AppRoles {
  AppRoles._();

  static const client = 'CLIENT';
  static const employe = 'EMPLOYE';
  static const admin = 'ADMIN';
  static const specialiste = 'SPECIALISTE';

  static List<String> parseRoles(dynamic raw) {
    if (raw is List) {
      return raw
          .map((e) => e.toString().trim().toUpperCase())
          .where((r) => r.isNotEmpty)
          .toList();
    }
    if (raw is String && raw.trim().isNotEmpty) {
      return [raw.trim().toUpperCase()];
    }
    return const [];
  }
}