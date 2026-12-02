import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mediliv/core/config/api_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:url_launcher/url_launcher.dart';

enum AppUpdateOutcome {
  none,
  patchReady,
  storeRecommended,
  storeRequired,
  webReloaded,
}

class AppUpdateResult {
  const AppUpdateResult({
    required this.outcome,
    this.message,
    this.storeUrl,
  });

  final AppUpdateOutcome outcome;
  final String? message;
  final String? storeUrl;
}

/// Mises à jour automatiques Mediliv :
/// - Android release Shorebird : patch OTA sans réinstaller
/// - Web : rechargement si une nouvelle version est déployée
/// - Magasin : seulement si une version native minimale est exigée
class AppUpdateService {
  AppUpdateService({
    ShorebirdUpdater? updater,
    http.Client? httpClient,
  })  : _updater = updater ?? ShorebirdUpdater(),
        _http = httpClient ?? http.Client();

  static const _webBuildKey = 'mediliv_web_build_id';

  final ShorebirdUpdater _updater;
  final http.Client _http;

  Future<AppUpdateResult> checkAndApply() async {
    if (kIsWeb) {
      return _checkWebBuild();
    }

    final patch = await _applyShorebirdPatch();
    if (patch != null) return patch;

    return _checkStorePolicy();
  }

  Future<AppUpdateResult?> _applyShorebirdPatch() async {
    if (!_updater.isAvailable) {
      debugPrint('Mediliv OTA : Shorebird indisponible (build debug / web).');
      return null;
    }
    try {
      final status = await _updater.checkForUpdate();
      if (status == UpdateStatus.upToDate) {
        return const AppUpdateResult(outcome: AppUpdateOutcome.none);
      }
      if (status == UpdateStatus.outdated ||
          status == UpdateStatus.restartRequired) {
        if (status == UpdateStatus.outdated) {
          await _updater.update();
        }
        return const AppUpdateResult(
          outcome: AppUpdateOutcome.patchReady,
          message:
              'Une mise à jour Mediliv a été installée. Redémarrez l’application pour l’activer.',
        );
      }
    } catch (e) {
      debugPrint('Mediliv OTA Shorebird : $e');
    }
    return null;
  }

  Future<AppUpdateResult> _checkStorePolicy() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final uri = Uri.parse('${ApiConfig.baseUrl}/mobile-app/update');
      final response = await _http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const AppUpdateResult(outcome: AppUpdateOutcome.none);
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final minVersion = (data['versionMinimale'] ?? '').toString();
      final latestVersion = (data['versionDerniere'] ?? '').toString();
      final storeUrl = (data['urlMagasin'] ?? '').toString();
      final current = info.version;

      if (minVersion.isNotEmpty && _isOlder(current, minVersion)) {
        return AppUpdateResult(
          outcome: AppUpdateOutcome.storeRequired,
          storeUrl: storeUrl.isEmpty ? null : storeUrl,
          message:
              'Cette version de Mediliv n’est plus supportée. Mettez à jour depuis le magasin.',
        );
      }
      if (latestVersion.isNotEmpty && _isOlder(current, latestVersion)) {
        return AppUpdateResult(
          outcome: AppUpdateOutcome.storeRecommended,
          storeUrl: storeUrl.isEmpty ? null : storeUrl,
          message: 'Une nouvelle version de Mediliv est disponible.',
        );
      }
    } catch (e) {
      debugPrint('Mediliv contrôle version magasin : $e');
    }
    return const AppUpdateResult(outcome: AppUpdateOutcome.none);
  }

  Future<AppUpdateResult> _checkWebBuild() async {
    try {
      final uri = Uri.base.resolve('version.json');
      final response = await _http
          .get(uri, headers: {'Cache-Control': 'no-cache'})
          .timeout(const Duration(seconds: 6));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const AppUpdateResult(outcome: AppUpdateOutcome.none);
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final buildId = (data['buildId'] ?? data['version'] ?? '').toString();
      if (buildId.isEmpty) {
        return const AppUpdateResult(outcome: AppUpdateOutcome.none);
      }
      final prefs = await SharedPreferences.getInstance();
      final known = prefs.getString(_webBuildKey);
      if (known == null) {
        await prefs.setString(_webBuildKey, buildId);
        return const AppUpdateResult(outcome: AppUpdateOutcome.none);
      }
      if (known == buildId) {
        return const AppUpdateResult(outcome: AppUpdateOutcome.none);
      }
      await prefs.setString(_webBuildKey, buildId);
      return const AppUpdateResult(
        outcome: AppUpdateOutcome.webReloaded,
        message: 'Nouvelle version web détectée.',
      );
    } catch (e) {
      debugPrint('Mediliv mise à jour web : $e');
      return const AppUpdateResult(outcome: AppUpdateOutcome.none);
    }
  }

  Future<void> openStore(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Compare semver simple a.b.c — true si [current] < [target].
  bool _isOlder(String current, String target) {
    List<int> parts(String value) => value
        .split('+')
        .first
        .split('.')
        .map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    final a = parts(current);
    final b = parts(target);
    final len = a.length > b.length ? a.length : b.length;
    for (var i = 0; i < len; i++) {
      final left = i < a.length ? a[i] : 0;
      final right = i < b.length ? b[i] : 0;
      if (left < right) return true;
      if (left > right) return false;
    }
    return false;
  }
}
