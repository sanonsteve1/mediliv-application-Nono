import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/pharmacies/domain/models/pharmacy.dart';

class ApiPharmacyRepository {
  ApiPharmacyRepository(this._api);

  final ApiClient _api;

  Future<List<Pharmacy>> getPharmacies() async {
    final data = await _api.get('/pharmacie/lister', auth: false);
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(_mapPharmacie)
        .toList();
  }

  Future<List<PharmacyDuty>> getDuties() async {
    final data = await _api.get('/pharmacie-garde/lister', auth: false);
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(_mapGarde)
        .toList();
  }

  Pharmacy _mapPharmacie(Map<String, dynamic> json) {
    final coords = _parsePoint(json['coordonnees']?.toString());
    return Pharmacy(
      id: json['idPharmacie']?.toString() ?? '',
      name: (json['nomPharmacie'] ?? '').toString(),
      address: (json['adresse'] ?? '').toString(),
      district: (json['quartier'] ?? json['commune'] ?? '').toString(),
      city: (json['ville'] ?? '').toString(),
      phoneNumber: (json['telephone'] ?? '').toString(),
      latitude: coords?.$1,
      longitude: coords?.$2,
      isActive: (json['statut']?.toString().toUpperCase() ?? 'ACTIF') == 'ACTIF',
    );
  }

  PharmacyDuty _mapGarde(Map<String, dynamic> json) {
    final debut = _dateApi(json['dateDebut']);
    final fin = _dateApi(json['dateFin']);
    final verifiee =
        json['statutValidation']?.toString().toUpperCase() == 'VALIDEE';
    final status = !verifiee || debut == null || fin == null
        ? PharmacyDutyStatus.informationAVerifier
        : _statutSelonDates(debut, fin);

    final debutAffiche = debut ?? DateTime.fromMillisecondsSinceEpoch(0);
    return PharmacyDuty(
      id: json['idGarde']?.toString() ?? '',
      pharmacyId: json['idPharmacie']?.toString() ?? '',
      startDate: debutAffiche,
      endDate: fin ?? debutAffiche,
      source: (json['sourceInformation'] ?? 'Mediliv').toString(),
      verifiedAt: _dateApi(json['dateVerification']) ?? debutAffiche,
      status: status,
    );
  }

  /// L’API envoie un OffsetDateTime en secondes (souvent avec une fraction),
  /// parfois en ISO-8601. Une date illisible ne doit pas être prise pour « maintenant ».
  DateTime? _dateApi(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) return _depuisEpoch(raw.toDouble());
    final text = raw.toString().trim();
    if (text.isEmpty) return null;
    final iso = DateTime.tryParse(text);
    if (iso != null) return iso.toLocal();
    return _depuisEpoch(double.tryParse(text));
  }

  DateTime? _depuisEpoch(double? value) {
    if (value == null || !value.isFinite || value <= 0) return null;
    final millis = value < 1000000000000 ? (value * 1000).round() : value.round();
    return DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true).toLocal();
  }

  PharmacyDutyStatus _statutSelonDates(DateTime debut, DateTime fin) {
    final now = DateTime.now();
    if (now.isBefore(debut)) return PharmacyDutyStatus.gardeAVenir;
    if (now.isAfter(fin)) return PharmacyDutyStatus.gardeTerminee;
    return PharmacyDutyStatus.deGardeActuellement;
  }

  /// Attend un WKT `POINT(lon lat)` si présent.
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
