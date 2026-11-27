import '../../src.dart';

/// Saytning web-formalari (POST) uchun Dio sozlamalari.
/// Laravel muvaffaqiyatli formadan keyin 302 redirect qaytarishi mumkin —
/// uni ham muvaffaqiyat deb hisoblaymiz.
abstract class WebRequestOptions {
  static bool _okStatus(int? status) => status != null && status < 400;

  static Options json() => Options(
        contentType: Headers.jsonContentType,
        validateStatus: _okStatus,
      );

  static Options form() => Options(
        contentType: Headers.formUrlEncodedContentType,
        validateStatus: _okStatus,
      );

  /// `FormData` uchun — Dio boundary bilan Content-Type'ni o'zi qo'yadi.
  static Options multipart() => Options(validateStatus: _okStatus);
}
