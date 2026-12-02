import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class LocationResult {
  const LocationResult({
    this.position,
    this.errorMessage,
    this.permissionDenied = false,
  });

  final Position? position;
  final String? errorMessage;
  final bool permissionDenied;

  bool get hasPosition => position != null;
}

class LocationService {
  Future<LocationResult> getCurrentPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          errorMessage:
              'La localisation est désactivée. Activez-la pour récupérer votre adresse.',
          permissionDenied: true,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult(
          errorMessage:
              'Autorisation refusée. Autorisez la localisation pour récupérer votre adresse.',
          permissionDenied: true,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return LocationResult(position: position);
    } catch (_) {
      return const LocationResult(
        errorMessage: 'Impossible d’obtenir votre position.',
        permissionDenied: true,
      );
    }
  }

  /// Adresse lisible à partir des coordonnées (ville, quartier, pays).
  Future<({String label, String city})?> describePosition(
    double latitude,
    double longitude,
  ) async {
    try {
      final uri = Uri.parse(
        'https://api.bigdatacloud.net/data/reverse-geocode-client'
        '?latitude=$latitude&longitude=$longitude&localityLanguage=fr',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }
      final data = response.body;
      final city = _jsonString(data, 'city');
      final locality = _jsonString(data, 'locality');
      final region = _jsonString(data, 'principalSubdivision');
      final country = _jsonString(data, 'countryName');
      final parts = <String>[];
      for (final part in [locality, city, region, country]) {
        if (part.isEmpty || parts.contains(part)) continue;
        parts.add(part);
      }
      if (parts.isEmpty) return null;
      return (label: parts.join(', '), city: city.isEmpty ? locality : city);
    } catch (_) {
      return null;
    }
  }

  String _jsonString(String body, String key) {
    final match = RegExp('"$key"\\s*:\\s*"([^"]*)"').firstMatch(body);
    return match?.group(1)?.trim() ?? '';
  }

  double distanceKm({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) {
    return Geolocator.distanceBetween(fromLat, fromLng, toLat, toLng) / 1000;
  }
}

final locationService = LocationService();
