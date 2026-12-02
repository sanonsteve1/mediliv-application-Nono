import 'package:mediliv/features/appointments/domain/models/appointment_status.dart';

class Appointment {
  const Appointment({
    required this.id,
    required this.reference,
    required this.userId,
    required this.specialistId,
    required this.specialistName,
    required this.specialty,
    required this.establishmentId,
    required this.establishmentName,
    required this.appointmentDate,
    required this.startTime,
    required this.endTime,
    required this.reason,
    required this.status,
    required this.createdAt,
    this.patientFirstName,
    this.patientLastName,
    this.patientPhone,
    this.consultationPrice,
  });

  final String id;
  final String reference;
  final String userId;
  final String specialistId;
  final String specialistName;
  final String specialty;
  final String establishmentId;
  final String establishmentName;
  final DateTime appointmentDate;
  final String startTime;
  final String endTime;
  final String reason;
  final AppointmentStatus status;
  final DateTime createdAt;
  final String? patientFirstName;
  final String? patientLastName;
  final String? patientPhone;
  final double? consultationPrice;

  bool get canModify =>
      status != AppointmentStatus.termine &&
      status != AppointmentStatus.annule &&
      status != AppointmentStatus.refuse;

  Appointment copyWith({
    DateTime? appointmentDate,
    String? startTime,
    String? endTime,
    String? reason,
    AppointmentStatus? status,
    String? specialistName,
    String? specialty,
    String? establishmentId,
    String? establishmentName,
    double? consultationPrice,
  }) {
    return Appointment(
      id: id,
      reference: reference,
      userId: userId,
      specialistId: specialistId,
      specialistName: specialistName ?? this.specialistName,
      specialty: specialty ?? this.specialty,
      establishmentId: establishmentId ?? this.establishmentId,
      establishmentName: establishmentName ?? this.establishmentName,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      createdAt: createdAt,
      patientFirstName: patientFirstName,
      patientLastName: patientLastName,
      patientPhone: patientPhone,
      consultationPrice: consultationPrice ?? this.consultationPrice,
    );
  }
}
