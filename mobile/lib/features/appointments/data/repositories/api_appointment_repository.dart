import 'package:mediliv/core/network/api_client.dart';
import 'package:mediliv/features/appointments/data/appointment_slot_service.dart';
import 'package:mediliv/features/appointments/domain/models/appointment.dart';
import 'package:mediliv/features/appointments/domain/models/appointment_slot.dart';
import 'package:mediliv/features/appointments/domain/models/appointment_status.dart';
import 'package:mediliv/features/specialists/domain/models/specialist.dart';

class ApiAppointmentRepository {
  ApiAppointmentRepository(this._api);

  final ApiClient _api;

  Future<List<Appointment>> list() async {
    final data = await _api.get('/rendez-vous/lister');
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(_map)
        .toList();
  }

  /// Règles hebdomadaires actives du spécialiste.
  Future<List<Map<String, dynamic>>> fetchAvailability(
    String specialistId,
  ) async {
    final data =
        await _api.get('/disponibilite-specialiste/lister', auth: false);
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .where(
          (json) =>
              json['idSpecialiste']?.toString() == specialistId &&
              (json['estActive'] as bool? ?? true),
        )
        .toList();
  }

  /// Créneaux générés pour les [daysAhead] prochains jours.
  Future<List<AppointmentSlot>> fetchSlots(
    String specialistId, {
    int daysAhead = 14,
  }) async {
    final rules = await fetchAvailability(specialistId);
    return AppointmentSlotService.generate(
      specialistId,
      rules,
      daysAhead: daysAhead,
    );
  }

  Future<Appointment> book({
    required Specialist specialist,
    required DateTime date,
    required String startTime,
    required String endTime,
    required String reason,
    required String userId,
  }) async {
    final numero =
        'RDV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final data = await _api.post(
      '/rendez-vous/enregistrer',
      body: {
        'numeroRendezVous': numero,
        'idUtilisateur': userId,
        'idSpecialiste': specialist.id,
        'dateRendezVous': _date(date),
        'heureDebut': _time(startTime),
        'heureFin': _time(endTime),
        'motif': reason,
        'modeConsultation': 'PRESENTIEL',
        'statut': 'EN_ATTENTE',
        'montant': specialist.consultationPrice?.round(),
      },
    );
    if (data is! Map<String, dynamic>) {
      throw StateError('Réponse rendez-vous invalide.');
    }
    return _map(data).copyWith(
      specialistName: specialist.fullName,
      specialty: specialist.specialty,
      establishmentId: specialist.establishmentId,
      establishmentName: specialist.establishmentName,
      consultationPrice: specialist.consultationPrice,
    );
  }

  Future<Appointment> reschedule({
    required Appointment current,
    required DateTime date,
    required String startTime,
    required String endTime,
    String? reason,
  }) async {
    final data = await _api.put(
      '/rendez-vous/modifier',
      body: {
        'idRendezVous': current.id,
        'numeroRendezVous': current.reference,
        'idUtilisateur': current.userId,
        'idSpecialiste': current.specialistId,
        'dateRendezVous': _date(date),
        'heureDebut': _time(startTime),
        'heureFin': _time(endTime),
        'motif': reason ?? current.reason,
        'modeConsultation': 'PRESENTIEL',
        'statut': 'EN_ATTENTE',
        'montant': current.consultationPrice?.round(),
      },
    );
    if (data is! Map<String, dynamic>) {
      throw StateError('Réponse rendez-vous invalide.');
    }
    return _map(data).copyWith(
      specialistName: current.specialistName,
      specialty: current.specialty,
      establishmentId: current.establishmentId,
      establishmentName: current.establishmentName,
      consultationPrice: current.consultationPrice,
    );
  }

  Future<void> cancel(Appointment current) async {
    await _api.put(
      '/rendez-vous/modifier',
      body: {
        'idRendezVous': current.id,
        'numeroRendezVous': current.reference,
        'idUtilisateur': current.userId,
        'idSpecialiste': current.specialistId,
        'dateRendezVous': _date(current.appointmentDate),
        'heureDebut': _time(current.startTime),
        'heureFin': _time(current.endTime),
        'motif': current.reason,
        'statut': 'ANNULE',
      },
    );
  }

  Appointment _map(Map<String, dynamic> json) {
    final date = DateTime.tryParse(json['dateRendezVous']?.toString() ?? '') ??
        DateTime.now();
    final created =
        DateTime.tryParse(json['dateCreation']?.toString() ?? '') ?? date;
    final montant = json['montant'];
    return Appointment(
      id: json['idRendezVous']?.toString() ?? '',
      reference: (json['numeroRendezVous'] ?? '').toString(),
      userId: json['idUtilisateur']?.toString() ?? '',
      specialistId: json['idSpecialiste']?.toString() ?? '',
      specialistName: 'Spécialiste',
      specialty: '',
      establishmentId: '',
      establishmentName: '',
      appointmentDate: date,
      startTime: _formatTimeFr(json['heureDebut']?.toString()),
      endTime: _formatTimeFr(json['heureFin']?.toString()),
      reason: (json['motif'] ?? '').toString(),
      status: _status(json['statut']?.toString()),
      createdAt: created,
      consultationPrice: montant is num ? montant.toDouble() : null,
    );
  }

  AppointmentStatus _status(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'CONFIRME':
        return AppointmentStatus.confirme;
      case 'TERMINE':
        return AppointmentStatus.termine;
      case 'ANNULE':
        return AppointmentStatus.annule;
      case 'REFUSE':
        return AppointmentStatus.refuse;
      case 'REPORTE':
        return AppointmentStatus.reporte;
      default:
        return AppointmentStatus.enAttente;
    }
  }

  String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Accepte "09 h 30" ou "09:30".
  String _time(String raw) {
    final digits = RegExp(r'(\d{1,2})\D+(\d{2})').firstMatch(raw);
    if (digits != null) {
      final h = digits.group(1)!.padLeft(2, '0');
      final m = digits.group(2)!;
      return '$h:$m:00';
    }
    if (raw.length >= 5) return '${raw.substring(0, 5)}:00';
    return '09:00:00';
  }

  String _formatTimeFr(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final parts = iso.split(':');
    if (parts.length < 2) return iso;
    return '${parts[0]} h ${parts[1]}';
  }
}
