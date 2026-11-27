/// O'zbek lotin yozuvidagi matnni kirill yozuviga o'giradi
/// (dizayn E10.11 — "Ўзбекча (кирилл)").
///
/// Ilova matnlari faqat lotin yozuvida yoziladi ([AppStrings] dagi `uz`),
/// kirill varianti shu qoidalar asosida avtomatik hosil qilinadi:
/// `sh → ш`, `ch → ч`, `o' → ў`, `g' → ғ`, `ya/yo/yu/ye → я/ё/ю/е`,
/// so'z boshidagi va unlidan keyingi `e → э`, tutuq belgisi `' → ъ`.
abstract class UzCyrillic {
  static final Map<String, String> _cache = {};

  /// Lotin yozuvida qoladigan so'zlar (brendlar, qisqartmalar).
  static const Set<String> _keepLatin = {
    'Jobbank', 'Google', 'Maps', 'Telegram', 'JPG', 'PNG', 'MB', 'SMS', 'ID', 'AI', 'km',
  };

  /// Qoidaga bo'ysunmaydigan so'zlar.
  static const Map<String, String> _overrides = {'Yandex': 'Яндекс'};

  static const Map<String, String> _single = {
    'a': 'а', 'b': 'б', 'c': 'ц', 'd': 'д', 'e': 'е', 'f': 'ф', 'g': 'г', 'h': 'ҳ',
    'i': 'и', 'j': 'ж', 'k': 'к', 'l': 'л', 'm': 'м', 'n': 'н', 'o': 'о', 'p': 'п',
    'q': 'қ', 'r': 'р', 's': 'с', 't': 'т', 'u': 'у', 'v': 'в', 'w': 'в', 'x': 'х',
    'y': 'й', 'z': 'з',
  };

  static const String _vowels = 'aeiouAEIOU';
  static const String _apostrophes = "'ʻʼ‘’`";

  static String convert(String text) {
    if (text.isEmpty) return text;
    if (_cache.length > 3000) _cache.clear();
    return _cache[text] ??= text.splitMapJoin(
      RegExp(r"[A-Za-z][A-Za-z'ʻʼ‘’`]*"),
      onMatch: (m) => _word(m[0]!, text, m.start),
      onNonMatch: (s) => s,
    );
  }

  static bool _isUpper(String ch) => ch != ch.toLowerCase();

  static String _case(String cyr, bool upper) => upper ? cyr.toUpperCase() : cyr;

  static String _word(String word, String source, int start) {
    // URL, e-pochta va @username — o'zgarmaydi.
    final before = start > 0 ? source[start - 1] : '';
    if (before == '@' || before == '/' || before == '.' || before == '_') return word;
    final bare = word.replaceAll(RegExp(r"['ʻʼ‘’`]+$"), '');
    if (_keepLatin.contains(bare)) return word;
    final override = _overrides[bare];
    if (override != null) return override + word.substring(bare.length);

    final out = StringBuffer();
    var i = 0;
    while (i < word.length) {
      final ch = word[i];
      final lower = ch.toLowerCase();
      final upper = _isUpper(ch);
      final next = i + 1 < word.length ? word[i + 1] : '';
      final nextLower = next.toLowerCase();
      final nextIsApostrophe = next.isNotEmpty && _apostrophes.contains(next);

      // o' → ў, g' → ғ
      if ((lower == 'o' || lower == 'g') && nextIsApostrophe) {
        out.write(_case(lower == 'o' ? 'ў' : 'ғ', upper));
        i += 2;
        continue;
      }
      // sh → ш, ch → ч
      if ((lower == 's' || lower == 'c') && nextLower == 'h') {
        out.write(_case(lower == 's' ? 'ш' : 'ч', upper));
        i += 2;
        continue;
      }
      // ya / yo / yu / ye → я / ё / ю / е (lekin "yo'" → "йў")
      if (lower == 'y' && 'aoue'.contains(nextLower) && nextLower.isNotEmpty) {
        final afterNext = i + 2 < word.length ? word[i + 2] : '';
        final isOApostrophe = nextLower == 'o' && afterNext.isNotEmpty && _apostrophes.contains(afterNext);
        if (!isOApostrophe) {
          const map = {'a': 'я', 'o': 'ё', 'u': 'ю', 'e': 'е'};
          out.write(_case(map[nextLower]!, upper));
          i += 2;
          continue;
        }
      }
      // e → э so'z boshida va unlidan keyin
      if (lower == 'e') {
        final prev = i > 0 ? word[i - 1] : '';
        final atStart = i == 0;
        final afterVowel = prev.isNotEmpty && _vowels.contains(prev);
        out.write(_case(atStart || afterVowel ? 'э' : 'е', upper));
        i += 1;
        continue;
      }
      // Tutuq belgisi → ъ (so'z oxiridagi apostrof — tirnoq, tashlab ketiladi)
      if (_apostrophes.contains(ch)) {
        if (i + 1 < word.length) out.write('ъ');
        i += 1;
        continue;
      }
      final mapped = _single[lower];
      out.write(mapped == null ? ch : _case(mapped, upper));
      i += 1;
    }
    var result = out.toString();
    // Butunlay katta harfli so'z ("TEZKOR") — katta harfda qoladi.
    if (word.length > 1 && word == word.toUpperCase() && word != word.toLowerCase()) {
      result = result.toUpperCase();
    }
    return result;
  }
}
