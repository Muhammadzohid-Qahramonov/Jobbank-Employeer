import 'package:flutter/services.dart';

import 'formatters.dart';

/// Summani kiritishda raqamlarni guruhlaydi: "145000" → "145 000".
class ThousandsInputFormatter extends TextInputFormatter {
  const ThousandsInputFormatter();

  /// "145 000" → 145000.
  static int parse(String text) => int.tryParse(text.replaceAll(RegExp(r'\D'), '')) ?? 0;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const TextEditingValue();
    if (digits.length > 12) return oldValue;
    final formatted = formatNumber(int.parse(digits));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
