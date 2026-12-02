import 'package:mediliv/core/config/api_config.dart';

/// Adresse complète d'un fichier enregistré par l'API (`/fichiers/...`).
/// Retourne `null` s'il n'y a pas de fichier.
String? mediaUrl(String? path) {
  final value = (path ?? '').trim();
  if (value.isEmpty) return null;
  if (value.startsWith('http://') || value.startsWith('https://')) {
    return value;
  }
  // Les fichiers sont servis à la racine de l'hôte, hors préfixe REST `/ws`.
  final host = ApiConfig.baseUrl.replaceFirst(RegExp(r'/ws/?$'), '');
  return value.startsWith('/') ? '$host$value' : '$host/$value';
}
