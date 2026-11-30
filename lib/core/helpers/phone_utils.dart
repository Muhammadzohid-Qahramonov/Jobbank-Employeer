/// O'zbekiston telefon raqamlari bilan ishlash.
/// Foydalanuvchi "90 123 45 67" ko'rinishida kiritadi (+998 prefiks alohida).
abstract class PhoneUtils {
  static String digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

  /// 9 xonali mahalliy raqam: "901234567".
  static String local9(String input) {
    var digits = digitsOnly(input);
    if (digits.length == 12 && digits.startsWith('998')) {
      digits = digits.substring(3);
    }
    return digits;
  }

  static bool isValid(String input) => local9(input).length == 9;

  /// "+998901234567" — buyurtma, login, ro'yxatdan o'tish uchun.
  static String toPlus998(String input) => '+998${local9(input)}';

  /// "998901234567" — tezkor buyurtma SMS'i uchun (sayt shunday yuboradi).
  static String to998(String input) => '998${local9(input)}';

  /// Ekranda ko'rsatish uchun: to'liq raqam — "+998 90 123 45 67",
  /// yashirin raqam (`*` bilan, masalan "998901****67" yoki
  /// "+998 (90) ***-**-21") — "+998 90 *** ** 21".
  static String display(String input) {
    final value = input.trim();
    if (value.isEmpty) return value;
    if (!value.contains('*')) return pretty(value);
    final digits = digitsOnly(value);
    final local = digits.startsWith('998') ? digits.substring(3) : digits;
    if (local.length < 4) return value;
    return '+998 ${local.substring(0, 2)} *** ** ${local.substring(local.length - 2)}';
  }

  /// "+998 90 123 45 67" — ekranda ko'rsatish uchun.
  static String pretty(String input) {
    final d = local9(input);
    if (d.length != 9) return input;
    return '+998 ${d.substring(0, 2)} ${d.substring(2, 5)} '
        '${d.substring(5, 7)} ${d.substring(7)}';
  }
}
