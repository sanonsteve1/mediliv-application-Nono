import 'package:mediliv/features/appointments/domain/models/appointment_slot.dart';

/// Génère les créneaux à partir des règles hebdomadaires de disponibilité
/// renvoyées par l'API (`/disponibilite-specialiste/lister`).
class AppointmentSlotService {
  const AppointmentSlotService._();

  /// [rules] : éléments JSON de disponibilité déjà filtrés par spécialiste.
  /// `jourSemaine` : 1 = lundi … 7 = dimanche.
  static List<AppointmentSlot> generate(
    String specialistId,
    List<Map<String, dynamic>> rules, {
    int daysAhead = 14,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final slots = <AppointmentSlot>[];

    for (var d = 0; d < daysAhead; d++) {
      final date = today.add(Duration(days: d));
      for (final rule in rules) {
        final day = (rule['jourSemaine'] as num?)?.toInt();
        if (day != date.weekday) continue;
        final start = _parseMinutes(rule['heureDebut']?.toString());
        final end = _parseMinutes(rule['heureFin']?.toString());
        if (start == null || end == null || end <= start) continue;
        final rawDuration = (rule['dureeCreneau'] as num?)?.toInt() ?? 30;
        final duration = rawDuration > 0 ? rawDuration : 30;

        var cursor = start;
        var index = 0;
        while (cursor + duration <= end) {
          final slotStart = DateTime(
            date.year,
            date.month,
            date.day,
          ).add(Duration(minutes: cursor));
          if (slotStart.isAfter(reference)) {
            slots.add(
              AppointmentSlot(
                id: '${specialistId}_${_dateKey(date)}_${rule['idDisponibilite'] ?? ''}_$index',
                specialistId: specialistId,
                date: date,
                startTime: formatMinutes(cursor),
                endTime: formatMinutes(cursor + duration),
                isAvailable: true,
              ),
            );
          }
          cursor += duration;
          index++;
        }
      }
    }

    slots.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      return a.startTime.compareTo(b.startTime);
    });
    return slots;
  }

  /// Jours (à minuit) comptant au moins un créneau libre.
  static Set<DateTime> availableDates(List<AppointmentSlot> slots) {
    return slots
        .where((s) => s.isAvailable)
        .map((s) => DateTime(s.date.year, s.date.month, s.date.day))
        .toSet();
  }

  static List<AppointmentSlot> slotsOnDate(
    List<AppointmentSlot> slots,
    DateTime day,
  ) {
    return slots
        .where(
          (s) =>
              s.date.year == day.year &&
              s.date.month == day.month &&
              s.date.day == day.day,
        )
        .toList();
  }

  /// Format d'affichage : `08 h 00`.
  static String formatMinutes(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h h $m';
  }

  static int? _parseMinutes(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final match = RegExp(r'(\d{1,2})\D+(\d{2})').firstMatch(raw);
    if (match == null) return null;
    final h = int.tryParse(match.group(1)!);
    final m = int.tryParse(match.group(2)!);
    if (h == null || m == null) return null;
    return h * 60 + m;
  }

  static String _dateKey(DateTime d) =>
      '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
}
