import 'dart:convert';

import '../../src.dart';

/// Laravel sessiya cookie'larini (`XSRF-TOKEN`, `*_session`) saqlaydi.
/// Ilova yopilib ochilganda ham login holati saqlanib qolishi uchun
/// SharedPreferences'ga yoziladi.
@lazySingleton
class CookieStore {
  static const String _storageKey = 'web_cookies';

  final SharedPreferencesService _prefs;
  final Map<String, String> _cookies = {};

  CookieStore(this._prefs) {
    final raw = _prefs.getString(key: _storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      decoded.forEach((key, value) => _cookies[key] = value.toString());
    } catch (_) {
      // buzilgan qiymat — e'tiborsiz qoldiramiz
    }
  }

  bool has(String name) => _cookies.containsKey(name);

  String? get(String name) => _cookies[name];

  /// `Cookie` sarlavhasi uchun qiymat: `a=1; b=2`.
  String get header =>
      _cookies.entries.map((e) => '${e.key}=${e.value}').join('; ');

  /// Javobdagi `Set-Cookie` sarlavhalarini o'qib, saqlaydi.
  void saveFromHeaders(Headers headers) {
    final setCookies = headers['set-cookie'];
    if (setCookies == null || setCookies.isEmpty) return;

    var changed = false;
    for (final raw in setCookies) {
      final parts = raw.split(';');
      final pair = parts.first;
      final index = pair.indexOf('=');
      if (index <= 0) continue;

      final name = pair.substring(0, index).trim();
      final value = pair.substring(index + 1).trim();

      if (value.isEmpty || value == 'deleted' || _isExpired(parts)) {
        if (_cookies.remove(name) != null) changed = true;
      } else if (_cookies[name] != value) {
        _cookies[name] = value;
        changed = true;
      }
    }
    if (changed) _persist();
  }

  void remove(String name) {
    if (_cookies.remove(name) != null) _persist();
  }

  Future<void> clear() async {
    _cookies.clear();
    await _prefs.remove(key: _storageKey);
  }

  bool _isExpired(List<String> attributes) {
    for (final attr in attributes.skip(1)) {
      final a = attr.trim().toLowerCase();
      if (a.startsWith('max-age=')) {
        final seconds = int.tryParse(a.substring(8));
        if (seconds != null && seconds <= 0) return true;
      }
      if (a.startsWith('expires=')) {
        try {
          final date = HttpDate.parse(attr.trim().substring(8));
          if (date.isBefore(DateTime.now())) return true;
        } catch (_) {}
      }
    }
    return false;
  }

  void _persist() {
    _prefs.setString(key: _storageKey, value: jsonEncode(_cookies));
  }
}
