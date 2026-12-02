import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/specialists/domain/models/specialist.dart';

class ApiSpecialistRepository {
  ApiSpecialistRepository(this._api);

  final ApiClient _api;

  Future<List<Specialist>> getSpecialists() async {
    final specialistsRaw = await _api.get('/specialiste/lister', auth: false);
    final linksRaw =
        await _api.get('/specialiste-specialite/lister', auth: false);
    final specialtiesRaw = await _api.get('/specialite/lister', auth: false);

    final specialtyById = <String, String>{};
    if (specialtiesRaw is List) {
      for (final s in specialtiesRaw.whereType<Map<String, dynamic>>()) {
        final id = s['idSpecialite']?.toString();
        final nom = s['nom']?.toString();
        if (id != null && nom != null) specialtyById[id] = nom;
      }
    }

    final specialtyBySpecialist = <String, String>{};
    if (linksRaw is List) {
      for (final l in linksRaw.whereType<Map<String, dynamic>>()) {
        final sid = l['idSpecialiste']?.toString();
        final spid = l['idSpecialite']?.toString();
        if (sid != null && spid != null && specialtyById[spid] != null) {
          specialtyBySpecialist.putIfAbsent(sid, () => specialtyById[spid]!);
        }
      }
    }

    if (specialistsRaw is! List) return const [];

    return specialistsRaw.whereType<Map<String, dynamic>>().map((json) {
      final id = json['idSpecialiste']?.toString() ?? '';
      final tarif = json['tarifConsultation'];
      final ordre = (json['numeroOrdre'] ?? '').toString();
      return Specialist(
        id: id,
        firstName: ordre.isNotEmpty ? ordre : 'Spécialiste',
        lastName: '',
        specialty: specialtyBySpecialist[id] ?? 'Spécialité',
        establishmentId: '',
        establishmentName: 'Établissement partenaire',
        city: '',
        district: '',
        address: '',
        description: (json['biographie'] ?? '').toString(),
        consultationPrice: tarif is num ? tarif.toDouble() : null,
        availabilityLabel: 'Voir les disponibilités',
        isActive: json['estActif'] == true,
        acceptsRemote: false,
      );
    }).toList();
  }

  Future<List<String>> getSpecialtyNames() async {
    final specialtiesRaw = await _api.get('/specialite/lister', auth: false);
    if (specialtiesRaw is! List) return const [];

    final names = specialtiesRaw
        .whereType<Map<String, dynamic>>()
        .map((s) => s['nom']?.toString())
        .whereType<String>()
        .where((n) => n.isNotEmpty)
        .toSet()
        .toList();
    names.sort();
    return names;
  }
}
