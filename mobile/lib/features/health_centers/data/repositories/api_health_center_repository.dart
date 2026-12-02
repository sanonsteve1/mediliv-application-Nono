import 'dart:convert';

import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/health_centers/domain/models/health_center.dart';

class ApiHealthCenterRepository {
  ApiHealthCenterRepository(this._api);

  final ApiClient _api;

  Future<List<HealthCenter>> getCenters() async {
    final typesRaw = await _api.get('/type-etablissement/lister', auth: false);
    final centersRaw =
        await _api.get('/etablissement-sante/lister', auth: false);

    final typeNameById = <String, String>{};
    if (typesRaw is List) {
      for (final t in typesRaw.whereType<Map<String, dynamic>>()) {
        final id = t['idType']?.toString();
        final nom = t['nom']?.toString();
        if (id != null && nom != null) typeNameById[id] = nom;
      }
    }

    if (centersRaw is! List) return const [];
    return centersRaw.whereType<Map<String, dynamic>>().map((json) {
      final typeName = typeNameById[json['idType']?.toString()] ?? '';
      final coords = _parsePoint(json['coordonnees']?.toString());
      return HealthCenter(
        id: json['idEtablissement']?.toString() ?? '',
        name: (json['nom'] ?? '').toString(),
        type: _mapType(typeName),
        address: (json['adresse'] ?? '').toString(),
        district: (json['commune'] ?? '').toString(),
        city: (json['ville'] ?? '').toString(),
        phoneNumber: (json['telephone'] ?? '').toString(),
        services: _parseServices(json['services']),
        openingHours: json['horaires']?.toString(),
        latitude: coords?.$1,
        longitude: coords?.$2,
      );
    }).toList();
  }

  HealthCenterType _mapType(String name) {
    final n = name.toLowerCase();
    if (n.contains('hôpital') || n.contains('hopital')) {
      return HealthCenterType.hopital;
    }
    if (n.contains('clinique')) return HealthCenterType.clinique;
    if (n.contains('laboratoire')) return HealthCenterType.laboratoire;
    if (n.contains('centre de santé') || n.contains('centre de sante')) {
      return HealthCenterType.centreDeSante;
    }
    if (n.contains('médical') || n.contains('medical')) {
      return HealthCenterType.centreMedical;
    }
    return HealthCenterType.centreMedical;
  }

  List<String> _parseServices(dynamic raw) {
    if (raw == null) return const [];
    if (raw is List) return raw.map((e) => e.toString()).toList();
    if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        return raw.isEmpty ? const [] : [raw];
      }
    }
    return const [];
  }

  (double, double)? _parsePoint(String? wkt) {
    if (wkt == null || wkt.isEmpty) return null;
    final match = RegExp(r'POINT\s*\(\s*([-\d.]+)\s+([-\d.]+)\s*\)',
            caseSensitive: false)
        .firstMatch(wkt);
    if (match == null) return null;
    final lon = double.tryParse(match.group(1)!);
    final lat = double.tryParse(match.group(2)!);
    if (lon == null || lat == null) return null;
    return (lat, lon);
  }
}
