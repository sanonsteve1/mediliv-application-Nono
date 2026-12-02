import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/order/domain/models/pickup_point.dart';

/// Points de retrait (points de vente) exposés par l'API.
class ApiPickupRepository {
  ApiPickupRepository(this._api);

  final ApiClient _api;

  Future<List<PickupPoint>> listActive() async {
    final data = await _api.get('/point-vente/lister');
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .where((json) => json['idPointVente'] != null)
        .map(
          (json) => PickupPoint(
            id: json['idPointVente'].toString(),
            name: (json['nom'] ?? '').toString(),
            address: (json['adresse'] ?? '').toString(),
            district: '',
            hours: 'Horaires selon pharmacie',
            isAvailable: json['estActif'] == true,
          ),
        )
        .toList();
  }
}
