import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/features/courier/data/api_courier_repository.dart';
import 'package:mediliv/features/courier/domain/courier_tour.dart';

final apiCourierRepositoryProvider = Provider<ApiCourierRepository>((ref) {
  return ApiCourierRepository(ref.watch(apiClientProvider));
});

final courierToursProvider =
    AsyncNotifierProvider<CourierToursNotifier, List<CourierTour>>(
  CourierToursNotifier.new,
);

class CourierToursNotifier extends AsyncNotifier<List<CourierTour>> {
  @override
  Future<List<CourierTour>> build() {
    return ref.read(apiCourierRepositoryProvider).list();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(apiCourierRepositoryProvider).list(),
    );
  }
}
