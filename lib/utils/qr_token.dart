/// Extrae el token público del cupón desde texto escaneado o pegado.
String extractCouponToken(String raw) {
  var s = raw.trim();
  if (s.isEmpty) return s;

  const prefix = 'fidelitity://coupon/';
  final lower = s.toLowerCase();
  if (lower.startsWith(prefix)) {
    s = s.substring(prefix.length);
  }

  // URL con path /coupon/TOKEN
  final uri = Uri.tryParse(s);
  if (uri != null && uri.pathSegments.isNotEmpty) {
    final idx = uri.pathSegments.indexOf('coupon');
    if (idx >= 0 && idx + 1 < uri.pathSegments.length) {
      return uri.pathSegments[idx + 1];
    }
  }

  return s.split('?').first.split('/').last.trim();
}
