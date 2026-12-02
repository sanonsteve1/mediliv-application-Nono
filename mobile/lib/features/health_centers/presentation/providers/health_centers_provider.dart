import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/core/services/location_service.dart';
import 'package:mediliv/features/health_centers/data/repositories/api_health_center_repository.dart';
import 'package:mediliv/features/health_centers/domain/models/health_center.dart';

enum HealthCenterViewMode { liste, carte }

class HealthCenterFilters {
  const HealthCenterFilters({
    this.query = '',
    this.city = '',
    this.district = '',
    this.type = HealthCenterType.tous,
  });

  final String query;
  final String city;
  final String district;
  final HealthCenterType type;

  HealthCenterFilters copyWith({
    String? query,
    String? city,
    String? district,
    HealthCenterType? type,
  }) {
    return HealthCenterFilters(
      query: query ?? this.query,
      city: city ?? this.city,
      district: district ?? this.district,
      type: type ?? this.type,
    );
  }
}

class HealthCenterSearchState {
  const HealthCenterSearchState({
    this.filters = const HealthCenterFilters(),
    this.viewMode = HealthCenterViewMode.liste,
    this.userLat,
    this.userLng,
    this.locationMessage,
  });

  final HealthCenterFilters filters;
  final HealthCenterViewMode viewMode;
  final double? userLat;
  final double? userLng;
  final String? locationMessage;
}

class HealthCenterSearchNotifier extends StateNotifier<HealthCenterSearchState> {
  HealthCenterSearchNotifier() : super(const HealthCenterSearchState());

  void setFilters(HealthCenterFilters filters) {
    state = HealthCenterSearchState(
      filters: filters,
      viewMode: state.viewMode,
      userLat: state.userLat,
      userLng: state.userLng,
      locationMessage: state.locationMessage,
    );
  }

  void setViewMode(HealthCenterViewMode mode) {
    state = HealthCenterSearchState(
      filters: state.filters,
      viewMode: mode,
      userLat: state.userLat,
      userLng: state.userLng,
      locationMessage: state.locationMessage,
    );
  }

  Future<void> locate() async {
    final result = await locationService.getCurrentPosition();
    if (result.hasPosition) {
      state = HealthCenterSearchState(
        filters: state.filters,
        viewMode: state.viewMode,
        userLat: result.position!.latitude,
        userLng: result.position!.longitude,
        locationMessage: 'Position obtenue. Distances estimatives.',
      );
    } else {
      state = HealthCenterSearchState(
        filters: state.filters,
        viewMode: state.viewMode,
        userLat: state.userLat,
        userLng: state.userLng,
        locationMessage: result.errorMessage,
      );
    }
  }
}

final healthCenterSearchProvider =
    StateNotifierProvider<HealthCenterSearchNotifier, HealthCenterSearchState>(
  (ref) => HealthCenterSearchNotifier(),
);

final healthCenterRepositoryProvider =
    Provider<ApiHealthCenterRepository>((ref) {
  return ApiHealthCenterRepository(ref.watch(apiClientProvider));
});

final healthCentersRemoteProvider = FutureProvider<List<HealthCenter>>((ref) {
  return ref.watch(healthCenterRepositoryProvider).getCenters();
});

class HealthCenterListItem {
  const HealthCenterListItem({required this.center, this.distanceKm});

  final HealthCenter center;
  final double? distanceKm;
}

final healthCentersListProvider =
    Provider<AsyncValue<List<HealthCenterListItem>>>((ref) {
  final search = ref.watch(healthCenterSearchProvider);
  final remote = ref.watch(healthCentersRemoteProvider);

  return remote.when(
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
    data: (centers) {
      final f = search.filters;
      var list = centers.toList();

      if (f.type != HealthCenterType.tous) {
        list = list.where((c) => c.type == f.type).toList();
      }
      if (f.query.isNotEmpty) {
        final q = f.query.toLowerCase();
        list = list
            .where(
              (c) =>
                  c.name.toLowerCase().contains(q) ||
                  c.city.toLowerCase().contains(q) ||
                  c.district.toLowerCase().contains(q),
            )
            .toList();
      }
      if (f.city.isNotEmpty) {
        list = list
            .where((c) => c.city.toLowerCase().contains(f.city.toLowerCase()))
            .toList();
      }
      if (f.district.isNotEmpty) {
        list = list
            .where(
              (c) =>
                  c.district.toLowerCase().contains(f.district.toLowerCase()),
            )
            .toList();
      }

      final items = list.map((c) {
        double? d;
        if (search.userLat != null &&
            search.userLng != null &&
            c.latitude != null &&
            c.longitude != null) {
          d = locationService.distanceKm(
            fromLat: search.userLat!,
            fromLng: search.userLng!,
            toLat: c.latitude!,
            toLng: c.longitude!,
          );
        }
        return HealthCenterListItem(center: c, distanceKm: d);
      }).toList();

      if (search.userLat != null) {
        items.sort(
          (a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999),
        );
      }
      return AsyncValue.data(items);
    },
  );
});
