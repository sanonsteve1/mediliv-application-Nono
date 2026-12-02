import 'package:mediliv/core/network/api_client.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.email = '',
    this.photo,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String? photo;
}

class ApiUserRepository {
  ApiUserRepository(this._api);

  final ApiClient _api;

  Future<UserProfile?> getById(String userId) async {
    final data = await _api.get('/utilisateur/rechercher/$userId');
    if (data is! Map<String, dynamic>) return null;
    return _map(data);
  }

  Future<UserProfile> update({
    required String userId,
    required String firstName,
    required String lastName,
    required String phone,
    String? email,
    String? photo,
  }) async {
    final data = await _api.put(
      '/utilisateur/modifier',
      body: {
        'idUtilisateur': userId,
        'prenom': firstName.trim(),
        'nom': lastName.trim(),
        'telephone': phone.trim(),
        'courriel': (email ?? '').trim().isEmpty ? null : email!.trim(),
        if (photo != null) 'photo': photo,
      },
    );
    if (data is! Map<String, dynamic>) {
      throw StateError('Réponse profil invalide.');
    }
    return _map(data);
  }

  UserProfile _map(Map<String, dynamic> json) {
    return UserProfile(
      id: json['idUtilisateur']?.toString() ?? '',
      firstName: (json['prenom'] ?? '').toString(),
      lastName: (json['nom'] ?? '').toString(),
      phone: (json['telephone'] ?? '').toString(),
      email: (json['courriel'] ?? '').toString(),
      photo: json['photo']?.toString(),
    );
  }
}
