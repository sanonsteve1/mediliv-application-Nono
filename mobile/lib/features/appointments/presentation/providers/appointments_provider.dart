import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/network/network_providers.dart';
import 'package:mediliv/core/network/session_provider.dart';
import 'package:mediliv/features/appointments/data/repositories/api_appointment_repository.dart';
import 'package:mediliv/features/appointments/domain/models/appointment.dart';
import 'package:mediliv/features/appointments/domain/models/appointment_slot.dart';
import 'package:mediliv/features/appointments/domain/models/appointment_status.dart';
import 'package:mediliv/features/specialists/domain/models/specialist.dart';

export 'package:mediliv/features/appointments/domain/models/appointment_status.dart'
    show AppointmentTab;

final appointmentRepositoryProvider = Provider<ApiAppointmentRepository>((ref) {
  return ApiAppointmentRepository(ref.watch(apiClientProvider));
});

/// Créneaux (14 prochains jours) générés depuis les disponibilités API.
final appointmentSlotsProvider =
    FutureProvider.autoDispose.family<List<AppointmentSlot>, String>(
  (ref, specialistId) {
    return ref.watch(appointmentRepositoryProvider).fetchSlots(specialistId);
  },
);

class AppointmentsNotifier extends StateNotifier<List<Appointment>> {
  AppointmentsNotifier(this._repository) : super(const []);

  final ApiAppointmentRepository _repository;

  Future<void> refresh() async {
    state = await _repository.list();
  }

  void clear() {
    state = const [];
  }

  bool isSlotTaken(
    String specialistId,
    DateTime date,
    String startTime, {
    String? excludingAppointmentId,
  }) {
    return state.any(
      (a) =>
          a.id != excludingAppointmentId &&
          a.specialistId == specialistId &&
          a.startTime == startTime &&
          a.appointmentDate.year == date.year &&
          a.appointmentDate.month == date.month &&
          a.appointmentDate.day == date.day &&
          a.status != AppointmentStatus.annule &&
          a.status != AppointmentStatus.refuse,
    );
  }

  Future<Appointment> book({
    required Specialist specialist,
    required DateTime date,
    required String startTime,
    required String endTime,
    required String reason,
    required String userId,
    required String patientFirstName,
    required String patientLastName,
    required String patientPhone,
  }) async {
    if (isSlotTaken(specialist.id, date, startTime)) {
      throw StateError(
        'Ce créneau vient d’être réservé. Choisissez un autre horaire.',
      );
    }
    final apt = await _repository.book(
      specialist: specialist,
      date: date,
      startTime: startTime,
      endTime: endTime,
      reason: reason,
      userId: userId,
    );
    final enriched = apt.copyWith(
      specialistName: specialist.fullName,
      specialty: specialist.specialty,
      establishmentId: specialist.establishmentId,
      establishmentName: specialist.establishmentName,
      consultationPrice: specialist.consultationPrice,
    );
    state = [enriched, ...state];
    return enriched;
  }

  Appointment? _find(String id) {
    for (final a in state) {
      if (a.id == id) return a;
    }
    return null;
  }

  Future<void> cancel(String id) async {
    final current = _find(id);
    if (current == null || current.status == AppointmentStatus.termine) return;
    await _repository.cancel(current);
    state = [
      for (final a in state)
        if (a.id == id) a.copyWith(status: AppointmentStatus.annule) else a,
    ];
  }

  Future<Appointment> reschedule({
    required String appointmentId,
    required DateTime date,
    required String startTime,
    required String endTime,
    String? reason,
  }) async {
    final current = _find(appointmentId);
    if (current == null) {
      throw StateError('Rendez-vous introuvable.');
    }
    if (!current.canModify) {
      throw StateError('Ce rendez-vous ne peut plus être modifié.');
    }
    if (isSlotTaken(
      current.specialistId,
      date,
      startTime,
      excludingAppointmentId: appointmentId,
    )) {
      throw StateError(
        'Ce créneau vient d’être réservé. Choisissez un autre horaire.',
      );
    }

    final updated = await _repository.reschedule(
      current: current,
      date: date,
      startTime: startTime,
      endTime: endTime,
      reason: reason,
    );
    state = [
      for (final a in state)
        if (a.id == appointmentId) updated else a,
    ];
    return updated;
  }

  Appointment? byId(String id) => _find(id);
}

final appointmentsProvider =
    StateNotifierProvider<AppointmentsNotifier, List<Appointment>>((ref) {
  final notifier =
      AppointmentsNotifier(ref.watch(appointmentRepositoryProvider));
  ref.listen<AsyncValue<AuthSession?>>(sessionProvider, (previous, next) {
    next.whenData((session) {
      if (session != null) {
        notifier.refresh();
      } else {
        notifier.clear();
      }
    });
  });
  return notifier;
});

final appointmentByIdProvider = Provider.family<Appointment?, String>((ref, id) {
  final list = ref.watch(appointmentsProvider);
  try {
    return list.firstWhere((a) => a.id == id);
  } catch (_) {
    return null;
  }
});

final appointmentTabProvider =
    StateProvider<AppointmentTab>((ref) => AppointmentTab.aVenir);

final filteredAppointmentsProvider = Provider<List<Appointment>>((ref) {
  final tab = ref.watch(appointmentTabProvider);
  final list = ref.watch(appointmentsProvider);
  switch (tab) {
    case AppointmentTab.aVenir:
      return list
          .where(
            (a) =>
                a.status == AppointmentStatus.enAttente ||
                a.status == AppointmentStatus.confirme ||
                a.status == AppointmentStatus.reporte,
          )
          .toList();
    case AppointmentTab.termines:
      return list.where((a) => a.status == AppointmentStatus.termine).toList();
    case AppointmentTab.annules:
      return list
          .where(
            (a) =>
                a.status == AppointmentStatus.annule ||
                a.status == AppointmentStatus.refuse,
          )
          .toList();
  }
});
