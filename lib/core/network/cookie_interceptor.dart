import '../../src.dart';

/// Saytning web-endpointlari (buyurtma, SMS, login) Laravel sessiyasi va
/// CSRF himoyasi bilan ishlaydi. Bu interceptor:
///  * har so'rovga saqlangan cookie'larni qo'shadi va yangilarini saqlaydi;
///  * POST/PUT/DELETE oldidan `XSRF-TOKEN` bo'lmasa, bosh sahifadan oladi;
///  * `X-XSRF-TOKEN` sarlavhasini qo'yadi;
///  * 419 (token eskirgan) bo'lsa, tokenni yangilab, so'rovni bir marta
///    qayta yuboradi.
class CookieInterceptor extends Interceptor {
  static const String _xsrfCookie = 'XSRF-TOKEN';
  static const String _retriedKey = 'csrf_retried';

  final Dio _dio;
  final CookieStore _store;
  final Dio _tokenDio;

  CookieInterceptor({required Dio dio, required CookieStore store})
      : _dio = dio,
        _store = store,
        _tokenDio = Dio(
          BaseOptions(
            baseUrl: ApiConst.baseUrl,
            responseType: ResponseType.plain,
            followRedirects: true,
            validateStatus: (_) => true,
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 20),
          ),
        );

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final method = options.method.toUpperCase();
    final isSafe = method == 'GET' || method == 'HEAD';
    if (!isSafe && !_store.has(_xsrfCookie)) {
      await _refreshCsrf();
    }
    _attach(options);
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _store.saveFromHeaders(response.headers);
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final response = err.response;
    if (response != null) _store.saveFromHeaders(response.headers);

    final options = err.requestOptions;
    if (response?.statusCode == 419 && options.extra[_retriedKey] != true) {
      try {
        _store.remove(_xsrfCookie);
        await _refreshCsrf();
        options.extra[_retriedKey] = true;
        _attach(options);
        final retried = await _dio.fetch(options);
        return handler.resolve(retried);
      } on DioException catch (e) {
        return handler.next(e);
      }
    }
    handler.next(err);
  }

  void _attach(RequestOptions options) {
    final cookieHeader = _store.header;
    if (cookieHeader.isNotEmpty) {
      options.headers['Cookie'] = cookieHeader;
    }
    final xsrf = _store.get(_xsrfCookie);
    if (xsrf != null) {
      try {
        options.headers['X-XSRF-TOKEN'] = Uri.decodeComponent(xsrf);
      } catch (_) {
        options.headers['X-XSRF-TOKEN'] = xsrf;
      }
    }
    options.headers['X-Requested-With'] = 'XMLHttpRequest';
  }

  Future<void> _refreshCsrf() async {
    try {
      final response = await _tokenDio.get(
        '/',
        options: Options(
          headers: {
            if (_store.header.isNotEmpty) 'Cookie': _store.header,
            'Accept': 'text/html',
          },
        ),
      );
      _store.saveFromHeaders(response.headers);
    } catch (_) {
      // tarmoq xatosi — asosiy so'rov o'zi xatoni qaytaradi
    }
  }
}
