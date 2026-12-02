import 'dart:async';

import 'package:http/http.dart';
import 'package:mediliv/core/network/api_exception.dart';

/// Transforme une erreur technique en phrase compréhensible.
String userFacingMessage(Object error, {String? fallback}) {
  if (error is ApiException) {
    return _fromStatus(error.statusCode, error.message, fallback);
  }
  final text = error.toString();
  if (error is TimeoutException || text.contains('TimeoutException')) {
    return 'La connexion a pris trop de temps. Réessayez.';
  }
  if (_isNetwork(error, text)) {
    return 'Connexion impossible. Vérifiez votre réseau, puis réessayez.';
  }
  if (text.contains('FormatException')) {
    return 'Le serveur a renvoyé une réponse inattendue. Réessayez dans un instant.';
  }
  return _readable(text) ??
      fallback ??
      'Une erreur est survenue. Réessayez.';
}

String _fromStatus(int? status, String message, String? fallback) {
  final readable = _readable(message);
  switch (status) {
    case 401:
      return readable ?? 'Numéro ou mot de passe incorrect.';
    case 403:
      return readable ?? 'Vous n’avez pas l’autorisation pour cette action.';
    case 404:
      return readable ?? 'Cette information est introuvable.';
    case 409:
      return readable ?? 'Cette information existe déjà.';
    case 400:
    case 422:
      return readable ?? 'Certaines informations sont incorrectes.';
    case 500:
    case 502:
    case 503:
      return 'Le service est momentanément indisponible. Réessayez dans un instant.';
    default:
      return readable ?? fallback ?? 'Une erreur est survenue. Réessayez.';
  }
}

bool _isNetwork(Object error, String text) {
  return error is ClientException ||
      text.contains('SocketException') ||
      text.contains('ClientException') ||
      text.contains('Failed host lookup') ||
      text.contains('Connection refused') ||
      text.contains('Connection reset') ||
      text.contains('Network is unreachable') ||
      text.contains('HandshakeException');
}

String? _readable(String raw) {
  var text = raw.trim();
  for (final prefix in ['Exception:', 'ApiException:', 'FormatException:']) {
    if (text.startsWith(prefix)) {
      text = text.substring(prefix.length).trim();
    }
  }
  if (text.isEmpty || _technical(text)) return null;
  if (text.length > 180) return null;
  return text;
}

bool _technical(String text) {
  final lower = text.toLowerCase();
  return lower.contains('exception') ||
      lower.contains('http://') ||
      lower.contains('https://') ||
      lower.contains('status code') ||
      lower.contains('socket') ||
      lower.contains('sql') ||
      lower.contains('null') ||
      lower.contains('stack') ||
      lower.contains('timeout') ||
      lower.contains('errno') ||
      lower.contains('xmlhttprequest');
}
