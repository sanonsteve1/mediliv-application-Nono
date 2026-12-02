/// Formatage de dates en français (démonstration locale).
String formatDateFr(DateTime date) {
  const months = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String formatTimeFr(DateTime date) {
  final h = date.hour.toString().padLeft(2, '0');
  final m = date.minute.toString().padLeft(2, '0');
  return '$h h $m';
}

String formatDateTimeFr(DateTime date) =>
    '${formatDateFr(date)} · ${formatTimeFr(date)}';
