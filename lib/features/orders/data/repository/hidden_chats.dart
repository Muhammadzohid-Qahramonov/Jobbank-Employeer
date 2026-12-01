import 'dart:convert';

import '../../../../src.dart';

/// "O'chirilgan" suhbatlar (shu qurilmada): buyurtma raqami → o'chirilgan vaqt.
class HiddenChats {
  static const _key = 'hidden_chats';

  final Map<String, int> _items;

  const HiddenChats(this._items);

  static HiddenChats load() {
    final raw = sl<SharedPreferencesService>().getString(key: _key);
    if (raw == null || raw.isEmpty) return const HiddenChats({});
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return HiddenChats({for (final e in map.entries) e.key: jsonInt(e.value)});
    } catch (_) {
      return const HiddenChats({});
    }
  }

  /// O'chirilgandan keyin yangi xabar kelmagan bo'lsa — yashiriladi.
  bool hides(ChatThreadEntity thread) {
    final at = _items[thread.orderNumber];
    return at != null && !thread.lastAt.isAfter(DateTime.fromMillisecondsSinceEpoch(at));
  }

  static Future<void> hide(ChatThreadEntity thread) {
    final items = {...load()._items, thread.orderNumber: DateTime.now().millisecondsSinceEpoch};
    return sl<SharedPreferencesService>().setString(key: _key, value: jsonEncode(items));
  }
}
