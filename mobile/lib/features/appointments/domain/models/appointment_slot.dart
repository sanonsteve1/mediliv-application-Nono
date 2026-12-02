class AppointmentSlot {
  const AppointmentSlot({
    required this.id,
    required this.specialistId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  final String id;
  final String specialistId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final bool isAvailable;
}
