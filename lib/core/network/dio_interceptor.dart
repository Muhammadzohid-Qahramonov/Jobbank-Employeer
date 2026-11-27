import '../../src.dart';

/// Mobil API so'rovlariga Sanctum Bearer token va til sarlavhasini qo'shadi,
/// 401 da tokenni o'chiradi (sessiya tugagan / akkaunt bloklangan).
class DioInterceptors extends Interceptor {
  final AuthTokenStore _tokens;

  DioInterceptors(this._tokens);

  static bool _isMobileApi(RequestOptions options) => options.path.startsWith(ApiConst.mobileApi);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Backend xabarlarini foydalanuvchi tilida qaytarishi uchun.
    options.headers['Accept-Language'] =
        AppLocale.current == AppLocale.uzCyrl ? AppLocale.uz : AppLocale.current;

    if (_isMobileApi(options) && !options.headers.containsKey('Authorization')) {
      final token = await _tokens.read();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    if (err.response?.statusCode == 401 &&
        _isMobileApi(options) &&
        options.headers.containsKey('Authorization')) {
      await _tokens.clear();
    }
    handler.next(err);
  }
}
