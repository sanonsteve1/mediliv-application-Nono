import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/profile/domain/models/user_address.dart';

class ApiAddressRepository {
  ApiAddressRepository(this._api);

  final ApiClient _api;

  Future<List<UserAddress>> listForUser(String userId) async {
    final data = await _api.get('/adresse-utilisateur/lister');
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .where((json) => json['idUtilisateur']?.toString() == userId)
        .map(_map)
        .toList();
  }

  Future<UserAddress> create(UserAddress address) async {
    final data = await _api.post(
      '/adresse-utilisateur/enregistrer',
      body: _toBody(address, includeId: false),
    );
    if (data is! Map<String, dynamic>) {
      throw StateError('Réponse adresse invalide.');
    }
    return _map(data);
  }

  Future<UserAddress> update(UserAddress address) async {
    final data = await _api.put(
      '/adresse-utilisateur/modifier',
      body: _toBody(address, includeId: true),
    );
    if (data is! Map<String, dynamic>) {
      throw StateError('Réponse adresse invalide.');
    }
    return _map(data);
  }

  Future<void> delete(String id) async {
    await _api.delete('/adresse-utilisateur/supprimer/$id');
  }

  Map<String, dynamic> _toBody(UserAddress a, {required bool includeId}) {
    return {
      if (includeId) 'idAdresse': a.id,
      'idUtilisateur': a.userId,
      'libelle': a.label,
      'telephone': a.phoneNumber,
      'pays': 'Burkina Faso',
      'ville': a.city,
      'quartier': a.district,
      'rue': a.street,
      'indication': a.landmark,
      'estAdressePrincipale': a.isDefault,
    };
  }

  UserAddress _map(Map<String, dynamic> json) {
    return UserAddress(
      id: json['idAdresse']?.toString() ?? '',
      userId: json['idUtilisateur']?.toString() ?? '',
      label: (json['libelle'] ?? '').toString(),
      city: (json['ville'] ?? '').toString(),
      district: (json['quartier'] ?? json['commune'] ?? '').toString(),
      street: (json['rue'] ?? '').toString(),
      landmark: json['indication']?.toString(),
      phoneNumber: json['telephone']?.toString(),
      isDefault: json['estAdressePrincipale'] == true,
    );
  }
}
