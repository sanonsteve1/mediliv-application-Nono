import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/admin/data/admin_schema.dart';

/// Lecture et écriture des données d'administration via l'API Spring Boot.
class AdminRepository {
  AdminRepository(this._api);

  final ApiClient _api;

  Future<List<AdminJson>> list(String path) async {
    final data = await _api.get(path);
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((raw) => Map<String, dynamic>.from(raw))
        .toList();
  }

  Future<AdminJson> create(AdminSpec spec, AdminJson body) async {
    final data = await _api.post('${spec.path}/enregistrer', body: body);
    return data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
  }

  Future<void> update(AdminSpec spec, AdminJson body) async {
    await _api.put('${spec.path}/modifier', body: body);
  }

  Future<void> delete(AdminSpec spec, String id) async {
    await _api.delete('${spec.path}/supprimer/$id');
  }

  /// Envoie une photo et retourne son chemin public (`/fichiers/...`).
  Future<String> uploadImage(List<int> bytes, String filename) {
    return _api.uploadImage(bytes: bytes, filename: filename);
  }

  Future<void> assignRole(String userId, String roleName) async {
    await _api.post(
      '/utilisateur/attribuer-role',
      body: {'idUtilisateur': userId, 'nomRole': roleName},
    );
  }

  Future<void> removeRole(String userId, String roleId) async {
    await _api.delete('/utilisateur-role/supprimer/$userId/$roleId');
  }
}
