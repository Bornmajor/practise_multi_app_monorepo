/// Formats integer cents for display: 1250 → "12.50".
/// Integer maths only – no floating-point rounding surprises.
String formatCents(int cents) {
  final sign = cents < 0 ? '-' : '';
  final abs = cents.abs();
  return '$sign${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
}
