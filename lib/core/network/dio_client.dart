import "../../src.dart";

@module
abstract class DioClient {
  @lazySingleton
  Dio provideDio(CookieStore cookieStore, AuthTokenStore tokenStore) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConst.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        responseType: ResponseType.json,
        followRedirects: true,
        maxRedirects: 5,
        contentType: Headers.jsonContentType,
        headers: {'Accept': 'application/json'},
        validateStatus: (status) =>
            status != null && status >= 200 && status < 300,
        // Server xato xabarini (422, 401 ...) o'qish uchun kerak.
        receiveDataWhenStatusError: true,
      ),
    );

    dio.interceptors.add(CookieInterceptor(dio: dio, store: cookieStore));
    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: false,
        requestBody: true,
        // Javob tanasi (buyurtmalar ro'yxati — minglab qator) har yangilanishda
        // konsolga chiqarilsa, debug'da telefon sezilarli qiziydi va qotadi.
        // Kerak bo'lsa: `flutter run --dart-define=HTTP_LOG_BODY=true`.
        responseBody: const bool.fromEnvironment('HTTP_LOG_BODY'),
        enabled: kDebugMode,
      ),
    );
    dio.interceptors.add(DioInterceptors(tokenStore));

    return dio;
  }
}
