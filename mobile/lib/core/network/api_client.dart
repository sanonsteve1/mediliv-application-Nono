import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mediliv/core/config/api_config.dart';
import 'package:mediliv/core/network/api_exception.dart';
import 'package:mediliv/core/network/token_storage.dart';
import 'package:mediliv/core/network/user_facing_message.dart';

class ApiClient {
  ApiClient({
    required TokenStorage tokenStorage,
    http.Client? httpClient,
  })  : _tokenStorage = tokenStorage,
        _http = httpClient ?? http.Client();

  final TokenStorage _tokenStorage;
  final http.Client _http;

  Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await _tokenStorage.read();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] =
            token.startsWith('Bearer ') ? token : 'Bearer $token';
      }
    }
    return headers;
  }

  Uri _uri(String path) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse('${ApiConfig.baseUrl}$normalized');
  }

  Future<dynamic> get(
    String path, {
    bool auth = true,
    Duration? timeout,
  }) async {
    try {
      final response = await _http
          .get(_uri(path), headers: await _headers(auth: auth))
          .timeout(timeout ?? ApiConfig.timeout);
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(userFacingMessage(e));
    }
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
    Duration? timeout,
  }) async {
    try {
      final response = await _http
          .post(
            _uri(path),
            headers: await _headers(auth: auth),
            body: body == null ? null : jsonEncode(body),
          )
          .timeout(timeout ?? ApiConfig.timeout);
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(userFacingMessage(e));
    }
  }

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    try {
      final response = await _http
          .put(
            _uri(path),
            headers: await _headers(auth: auth),
            body: body == null ? null : jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(userFacingMessage(e));
    }
  }

  Future<dynamic> delete(String path, {bool auth = true}) async {
    try {
      final response = await _http
          .delete(_uri(path), headers: await _headers(auth: auth))
          .timeout(ApiConfig.timeout);
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(userFacingMessage(e));
    }
  }

  /// Envoie une image et retourne son chemin public (`/fichiers/...`).
  /// Le serveur valide le format d'après l'extension de [filename].
  Future<String> uploadImage({
    required List<int> bytes,
    required String filename,
    String folder = 'produits',
  }) async {
    try {
      final request = http.MultipartRequest('POST', _uri('/fichier/upload'))
        ..fields['dossier'] = folder
        ..files.add(
          http.MultipartFile.fromBytes('fichier', bytes, filename: filename),
        );
      // Le Content-Type multipart (avec sa frontière) est posé par la requête.
      final headers = await _headers()
        ..remove('Content-Type');
      request.headers.addAll(headers);

      final streamed =
          await _http.send(request).timeout(const Duration(seconds: 60));
      final data = _decode(await http.Response.fromStream(streamed));
      final url = data is Map ? (data['url'] ?? '').toString() : '';
      if (url.isEmpty) throw ApiException('Réponse d’envoi invalide.');
      return url;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(userFacingMessage(e));
    }
  }

  dynamic _decode(http.Response response) {
    final raw = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return raw;
    }

    var message = '';
    if (raw is Map) {
      message = (raw['messageAvecCode'] ??
              raw['message'] ??
              raw['detail'] ??
              raw['error'] ??
              '')
          .toString();
    }
    throw ApiException(
      userFacingMessage(
        ApiException(message, statusCode: response.statusCode),
      ),
      statusCode: response.statusCode,
    );
  }
}
