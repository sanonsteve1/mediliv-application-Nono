import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/courier/domain/courier_tour.dart';

class ApiCourierRepository {
  ApiCourierRepository(this._api);

  final ApiClient _api;

  Future<List<CourierTour>> list() async {
    final data = await _api.get('/livraison/tournees');
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(CourierTour.fromJson)
        .where((tour) => tour.id.isNotEmpty)
        .toList();
  }

  Future<CourierTour> take(String id) async {
    final data = await _api.post('/livraison/prendre/$id');
    if (data is! Map<String, dynamic>) {
      throw StateError('Réponse de prise en charge invalide.');
    }
    return CourierTour.fromJson(data);
  }

  Future<CourierTour> updateStatus({
    required String id,
    required String status,
    double? latitude,
    double? longitude,
    String? comment,
    bool? cashCollected,
  }) async {
    final data = await _api.post(
      '/livraison/statut/$id',
      body: {
        'statut': status,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (comment != null && comment.isNotEmpty) 'commentaire': comment,
        if (cashCollected != null) 'paiementEncaisse': cashCollected,
      },
    );
    if (data is! Map<String, dynamic>) {
      throw StateError('Réponse de statut invalide.');
    }
    return CourierTour.fromJson(data);
  }
}
