/// Configuration de l'API Spring Boot Mediliv (`/ws`).
class ApiConfig {
  ApiConfig._();

  /// Même hôte que le front déployé (`environment.apiUrl`).
  /// Nginx expose Spring sur `/ws/`.
  /// Surcharge locale : `--dart-define=API_BASE_URL=http://127.0.0.1:8070/ws`
  static const String deployedBaseUrl = 'https://mediliv.duckdns.org/ws';

  static String get baseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    return deployedBaseUrl;
  }

  static const Duration timeout = Duration(seconds: 20);

  /// WebSocket STOMP temps réel (hors préfixe `/ws` REST).
  static String get syncWebSocketUrl {
    final httpBase = baseUrl.replaceFirst(RegExp(r'/ws$'), '');
    final wsBase = httpBase
        .replaceFirst('https://', 'wss://')
        .replaceFirst('http://', 'ws://');
    return '$wsBase/ws-sync';
  }
}
