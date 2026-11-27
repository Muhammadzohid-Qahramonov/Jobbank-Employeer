import '../../src.dart';

/// Mobil API javob qobig'i: `{success, message, data}`.
abstract final class ApiEnvelope {
  /// `success: false` bo'lsa [ServerException] tashlaydi.
  static Map<String, dynamic> ensure(dynamic body) {
    final map = jsonMap(body);
    if (map['success'] == false) {
      throw ServerException(jsonStringOrNull(map['message']) ?? jsonStringOrNull(map['error']) ?? "Xatolik yuz berdi");
    }
    return map;
  }

  /// `data` qismi (Map yoki List bo'lishi mumkin).
  static dynamic data(dynamic body) => ensure(body)['data'];

  /// `data` ni Map sifatida.
  static Map<String, dynamic> dataMap(dynamic body) => jsonMap(data(body));

  /// `data` ichidagi ro'yxat: `data` ning o'zi List bo'lsa yoki `data[key]`.
  static List<Map<String, dynamic>> list(dynamic body, [String? key]) {
    final map = ensure(body);
    final data = map['data'];
    final raw = data is List ? data : jsonList(key == null ? null : jsonMap(data)[key]);
    return [for (final item in raw) jsonMap(item)];
  }

  /// `message` (muvaffaqiyat xabari).
  static String? message(dynamic body) => jsonStringOrNull(jsonMap(body)['message']);
}
