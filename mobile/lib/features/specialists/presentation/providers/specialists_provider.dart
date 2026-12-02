import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/features/specialists/data/repositories/api_specialist_repository.dart';
import 'package:mediliv/features/specialists/domain/models/specialist.dart';

class SpecialistFilters {
  const SpecialistFilters({
    this.query = '',
    this.specialty,
    this.city,
    this.district,
    this.establishment,
    this.availableOnly = false,
    this.remoteOnly = false,
  });

  final String query;
  final String? specialty;
  final String? city;
  final String? district;
  final String? establishment;
  final bool availableOnly;
  final bool remoteOnly;

  SpecialistFilters copyWith({
    String? query,
    String? specialty,
    String? city,
    String? district,
    String? establishment,
    bool? availableOnly,
    bool? remoteOnly,
    bool clearSpecialty = false,
    bool clearCity = false,
    bool clearDistrict = false,
    bool clearEstablishment = false,
  }) {
    return SpecialistFilters(
      query: query ?? this.query,
      specialty: clearSpecialty ? null : (specialty ?? this.specialty),
      city: clearCity ? null : (city ?? this.city),
      district: clearDistrict ? null : (district ?? this.district),
      establishment:
          clearEstablishment ? null : (establishment ?? this.establishment),
      availableOnly: availableOnly ?? this.availableOnly,
      remoteOnly: remoteOnly ?? this.remoteOnly,
    );
  }
}

final specialistFiltersProvider =
    StateProvider<SpecialistFilters>((ref) => const SpecialistFilters());

final specialistRepositoryProvider = Provider<ApiSpecialistRepository>((ref) {
  return ApiSpecialistRepository(ref.watch(apiClientProvider));
});

final specialtiesProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(specialistRepositoryProvider).getSpecialtyNames();
});

final specialistsAsyncProvider =
    FutureProvider.autoDispose<List<Specialist>>((ref) async {
  final filters = ref.watch(specialistFiltersProvider);
  var list = await ref.watch(specialistRepositoryProvider).getSpecialists();
  list = list.where((s) => s.isActive).toList();

  final q = filters.query.trim().toLowerCase();
  if (q.isNotEmpty) {
    list = list
        .where(
          (s) =>
              s.fullName.toLowerCase().contains(q) ||
              s.specialty.toLowerCase().contains(q) ||
              s.establishmentName.toLowerCase().contains(q) ||
              s.city.toLowerCase().contains(q) ||
              s.district.toLowerCase().contains(q),
        )
        .toList();
  }
  if (filters.specialty != null) {
    list = list.where((s) => s.specialty == filters.specialty).toList();
  }
  if (filters.city != null && filters.city!.isNotEmpty) {
    list = list
        .where((s) => s.city.toLowerCase().contains(filters.city!.toLowerCase()))
        .toList();
  }
  if (filters.district != null && filters.district!.isNotEmpty) {
    list = list
        .where(
          (s) =>
              s.district.toLowerCase().contains(filters.district!.toLowerCase()),
        )
        .toList();
  }
  if (filters.establishment != null && filters.establishment!.isNotEmpty) {
    list = list
        .where(
          (s) => s.establishmentName
              .toLowerCase()
              .contains(filters.establishment!.toLowerCase()),
        )
        .toList();
  }
  if (filters.remoteOnly) {
    list = list.where((s) => s.acceptsRemote).toList();
  }
  return list;
});

final specialistByIdProvider =
    Provider.family<Specialist?, String>((ref, id) {
  final async = ref.watch(specialistsAsyncProvider);
  return async.maybeWhen(
    data: (list) {
      try {
        return list.firstWhere((s) => s.id == id);
      } catch (_) {
        return null;
      }
    },
    orElse: () => null,
  );
});

final favoriteSpecialistIdsProvider =
    StateNotifierProvider<FavoriteSpecialistsNotifier, Set<String>>(
  (ref) => FavoriteSpecialistsNotifier(),
);

class FavoriteSpecialistsNotifier extends StateNotifier<Set<String>> {
  FavoriteSpecialistsNotifier() : super({});

  void toggle(String id) {
    if (state.contains(id)) {
      state = {...state}..remove(id);
    } else {
      state = {...state, id};
    }
  }

  bool contains(String id) => state.contains(id);
}
