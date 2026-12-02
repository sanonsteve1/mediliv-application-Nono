/// Formatage des montants en FCFA (ex. 4 500 FCFA).
String formatFcfa(num amount) {
  final value = amount.round();
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final reverseIndex = digits.length - i;
    buffer.write(digits[i]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) {
      buffer.write('\u00A0');
    }
  }
  return '$buffer FCFA';
}
