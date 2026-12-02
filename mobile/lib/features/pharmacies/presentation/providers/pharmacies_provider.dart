import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/core/services/location_service.dart';
import 'package:mediliv/features/pharmacies/data/repositories/api_pharmacy_repository.dart';
import 'package:mediliv/features/pharmacies/domain/models/pharmacy.dart';

class PharmacyFilters {
  const PharmacyFilters({
    this.city = '',
    this.district = '',
    this.nearbyOnly = false,
    this.onDutyNow = false,
    this.nightOnly = false,
    this.holidayOnly = false,
  });

  final String city;
  final String district;
  final bool nearbyOnly;
  final bool onDutyNow;
  final bool nightOnly;
  final bool holidayOnly;

  PharmacyFilters copyWith({
    String? city,
    String? district,
    bool? nearbyOnly,
    bool? onDutyNow,
    bool? nightOnly,
    bool? holidayOnly,
  }) {
    return PharmacyFilters(
      city: city ?? this.city,
      district: district ?? this.district,
      nearbyOnly: nearbyOnly ?? this.nearbyOnly,
      onDutyNow: onDutyNow ?? this.onDutyNow,
      nightOnly: nightOnly ?? this.nightOnly,
      holidayOnly: holidayOnly ?? this.holidayOnly,
    );
  }
}

class PharmacySearchState {
  const PharmacySearchState({
    this.filters = const PharmacyFilters(),
    this.userLat,
    this.userLng,
    this.locationMessage,
    this.dutySourceAvailable = true,
  });

  final PharmacyFilters filters;
  final double? userLat;
  final double? userLng;
  final String? locationMessage;
  final bool dutySourceAvailable;
}

class PharmacySearchNotifier extends StateNotifier<PharmacySearchState> {
  PharmacySearchNotifier() : super(const PharmacySearchState());

  void setFilters(PharmacyFilters filters) {
    state = PharmacySearchState(
      filters: filters,
      userLat: state.userLat,
      userLng: state.userLng,
      locationMessage: state.locationMessage,
      dutySourceAvailable: state.dutySourceAvailable,
    );
  }

  Future<void> locate() async {
    final result = await locationService.getCurrentPosition();
    if (result.hasPosition) {
      state = PharmacySearchState(
        filters: state.filters.copyWith(nearbyOnly: true),
        userLat: result.position!.latitude,
        userLng: result.position!.longitude,
        locationMessage: 'Position obtenue. Les distances sont estimatives.',
        dutySourceAvailable: state.dutySourceAvailable,
      );
    } else {
      state = PharmacySearchState(
        filters: state.filters,
        userLat: state.userLat,
        userLng: state.userLng,
        locationMessage: result.errorMessage,
        dutySourceAvailable: state.dutySourceAvailable,
      );
    }
  }
}

final pharmacySearchProvider =
    StateNotifierProvider<PharmacySearchNotifier, PharmacySearchState>(
  (ref) => PharmacySearchNotifier(),
);

final pharmacyRepositoryProvider = Provider<ApiPharmacyRepository>((ref) {
  return ApiPharmacyRepository(ref.watch(apiClientProvider));
});

final pharmaciesRemoteProvider = FutureProvider<List<Pharmacy>>((ref) {
  return ref.watch(pharmacyRepositoryProvider).getPharmacies();
});

final pharmacyDutiesRemoteProvider = FutureProvider<List<PharmacyDuty>>((ref) {
  return ref.watch(pharmacyRepositoryProvider).getDuties();
});

final pharmacyDutyListProvider = Provider<AsyncValue<List<PharmacyDutyView>>>((ref) {
  final search = ref.watch(pharmacySearchProvider);
  final pharmaciesAsync = ref.watch(pharmaciesRemoteProvider);
  final dutiesAsync = ref.watch(pharmacyDutiesRemoteProvider);

  if (pharmaciesAsync.isLoading || dutiesAsync.isLoading) {
    return const AsyncValue.loading();
  }
  if (pharmaciesAsync.hasError) {
    return AsyncValue.error(pharmaciesAsync.error!, StackTrace.current);
  }
  if (dutiesAsync.hasError) {
    return AsyncValue.error(dutiesAsync.error!, StackTrace.current);
  }

  final pharmacies = pharmaciesAsync.value ?? const <Pharmacy>[];
  final duties = dutiesAsync.value ?? const <PharmacyDuty>[];
  final pharmacyById = {for (final p in pharmacies) p.id: p};
  final now = DateTime.now();

  var views = <PharmacyDutyView>[];
  for (final duty in duties) {
    final pharmacy = pharmacyById[duty.pharmacyId];
    if (pharmacy == null || !pharmacy.isActive) continue;

    var status = duty.status;
    if (duty.endDate.isBefore(now)) {
      status = PharmacyDutyStatus.gardeTerminee;
    } else if (duty.startDate.isAfter(now)) {
      status = PharmacyDutyStatus.gardeAVenir;
    }

    final resolved = PharmacyDuty(
      id: duty.id,
      pharmacyId: duty.pharmacyId,
      startDate: duty.startDate,
      endDate: duty.endDate,
      source: duty.source,
      verifiedAt: duty.verifiedAt,
      status: status,
      isNight: duty.isNight,
      isHoliday: duty.isHoliday,
    );

    double? distance;
    if (search.userLat != null &&
        search.userLng != null &&
        pharmacy.latitude != null &&
        pharmacy.longitude != null) {
      distance = locationService.distanceKm(
        fromLat: search.userLat!,
        fromLng: search.userLng!,
        toLat: pharmacy.latitude!,
        toLng: pharmacy.longitude!,
      );
    }

    views.add(
      PharmacyDutyView(pharmacy: pharmacy, duty: resolved, distanceKm: distance),
    );
  }

  final f = search.filters;
  if (f.city.isNotEmpty) {
    views = views
        .where(
          (v) => v.pharmacy.city.toLowerCase().contains(f.city.toLowerCase()),
        )
        .toList();
  }
  if (f.district.isNotEmpty) {
    views = views
        .where(
          (v) => v.pharmacy.district
              .toLowerCase()
              .contains(f.district.toLowerCase()),
        )
        .toList();
  }
  if (f.onDutyNow) {
    views = views
        .where(
          (v) =>
              v.duty.status == PharmacyDutyStatus.deGardeActuellement ||
              v.duty.status == PharmacyDutyStatus.informationAVerifier,
        )
        .where(
          (v) =>
              !v.duty.startDate.isAfter(now) && !v.duty.endDate.isBefore(now),
        )
        .toList();
  }
  if (f.nightOnly) {
    views = views.where((v) => v.duty.isNight).toList();
  }
  if (f.holidayOnly) {
    views = views.where((v) => v.duty.isHoliday).toList();
  }
  if (f.nearbyOnly && search.userLat != null) {
    views = views.where((v) => v.distanceKm != null).toList()
      ..sort((a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
  } else {
    views.sort(
      (a, b) => _rangGarde(a.duty.status).compareTo(_rangGarde(b.duty.status)),
    );
  }

  return AsyncValue.data(views);
});

int _rangGarde(PharmacyDutyStatus status) {
  switch (status) {
    case PharmacyDutyStatus.deGardeActuellement:
      return 0;
    case PharmacyDutyStatus.gardeAVenir:
      return 1;
    case PharmacyDutyStatus.informationAVerifier:
      return 2;
    case PharmacyDutyStatus.gardeTerminee:
      return 3;
  }
}
