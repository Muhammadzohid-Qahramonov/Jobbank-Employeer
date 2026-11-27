/// Narxni "350 000 so'm" ko'rinishida formatlaydi.
/// intl locale ma'lumotiga bog'liq bo'lmaslik uchun qo'lda guruhlaymiz.
String formatSum(num value, {String currency = "so'm"}) {
  return '${formatNumber(value)} $currency';
}

/// 1250000 → "1 250 000".
String formatNumber(num value) {
  final digits = value.round().abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  final sign = value < 0 ? '-' : '';
  return '$sign${buffer.toString()}';
}
