import '../../src.dart';

/// `GET /public/app-config` — usta ilovasi versiyasi (majburiy yangilash) va
/// qo'llab-quvvatlash kontaktlari. Natija sessiya davomida keshlanadi;
/// yuklanmasa [AppConstants] dagi standart qiymatlar ishlatiladi.
class AppConfig {
  final String latestVersion;
  final String minVersion;
  final String? storeUrl;
  final String supportPhone;
  final String supportTelegram;
  final String? supportEmail;

  /// Real vaqt (Pusher): `realtime {key, cluster, auth_endpoint, force_tls}`.
  final String? realtimeKey;
  final String? realtimeCluster;
  final String? realtimeAuthEndpoint;
  final bool realtimeForceTls;

  const AppConfig({
    this.latestVersion = AppConstants.appVersion,
    this.minVersion = AppConstants.appVersion,
    this.storeUrl,
    this.supportPhone = AppConstants.supportPhone,
    this.supportTelegram = AppConstants.supportTelegram,
    this.supportEmail,
    this.realtimeKey,
    this.realtimeCluster,
    this.realtimeAuthEndpoint,
    this.realtimeForceTls = true,
  });

  /// Pusher sozlamalari to'liqmi.
  bool get hasRealtime => realtimeKey != null && realtimeCluster != null && realtimeAuthEndpoint != null;

  /// Joriy versiya [minVersion] dan past — yangilash majburiy.
  bool get forceUpdate => compareVersions(AppConstants.appVersion, minVersion) < 0;

  /// "1.2.0" va "1.10.1" ni solishtiradi: manfiy — [a] eskiroq.
  static int compareVersions(String a, String b) {
    List<int> parts(String v) => [for (final p in v.split('.')) int.tryParse(p.replaceAll(RegExp(r'\D'), '')) ?? 0];
    final x = parts(a);
    final y = parts(b);
    for (var i = 0; i < 3; i++) {
      final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
      if (d != 0) return d;
    }
    return 0;
  }
}

@lazySingleton
class AppConfigService {
  final Dio _dio;

  AppConfigService(this._dio);

  AppConfig? _cached;

  /// Oxirgi yuklangan sozlamalar (yuklanmagan bo'lsa — standart).
  AppConfig get current => _cached ?? const AppConfig();

  Future<AppConfig> load() async {
    final cached = _cached;
    if (cached != null || StaticMode.enabled) return current;
    try {
      final response = await _dio.get(ApiConst.appConfig).timeout(const Duration(seconds: 8));
      final data = ApiEnvelope.dataMap(response.data);
      final app = jsonMap(jsonMap(data['provider_app'])[Platform.isIOS ? 'ios' : 'android']);
      // Aloqa: `support {phone, telegram, email}` yoki yuqori darajadagi
      // `support_phone`, `telegram`, `support_email`.
      final support = jsonMap(data['support']);
      final realtime = jsonMap(data['realtime']);
      String? rt(String key) {
        final value = jsonStringOrNull(realtime[key])?.trim();
        return value == null || value.isEmpty ? null : value;
      }
      final telegram = (jsonStringOrNull(support['telegram']) ?? jsonStringOrNull(data['telegram']))?.replaceAll('@', '');
      return _cached = AppConfig(
        latestVersion: jsonStringOrNull(app['latest_version']) ?? AppConstants.appVersion,
        minVersion: jsonStringOrNull(app['min_version']) ?? AppConstants.appVersion,
        storeUrl: jsonStringOrNull(app['store_url']),
        supportPhone: jsonStringOrNull(support['phone']) ?? jsonStringOrNull(data['support_phone']) ?? AppConstants.supportPhone,
        supportTelegram: telegram ?? AppConstants.supportTelegram,
        supportEmail: jsonStringOrNull(support['email']) ?? jsonStringOrNull(data['support_email']),
        realtimeKey: rt('key'),
        realtimeCluster: rt('cluster'),
        realtimeAuthEndpoint: rt('auth_endpoint'),
        realtimeForceTls: realtime['force_tls'] != false,
      );
    } catch (_) {
      return current;
    }
  }

  /// `GET /public/pages/{slug}` (`provider-terms | privacy | about`) —
  /// `Accept-Language` tilida. Matn bo'lmasa (404) yoki xato — `null`.
  Future<AppPage?> page(String slug) async {
    if (StaticMode.enabled) return null;
    try {
      final response = await _dio.get(ApiConst.page(slug)).timeout(const Duration(seconds: 10));
      final data = ApiEnvelope.dataMap(response.data);
      final sections = [
        for (final section in jsonList(data['sections']).map(jsonMap))
          (jsonString(section['title']), jsonString(section['body'])),
      ];
      if (sections.isEmpty) return null;
      return AppPage(
        title: jsonString(data['title']),
        updatedAt: jsonDate(data['updated_at']),
        sections: sections,
      );
    } catch (_) {
      return null;
    }
  }

  /// `GET /public/stats` — `providers_count`, `orders_count`, `average_rating`.
  Future<({int providers, int orders, double rating})?> stats() async {
    if (StaticMode.enabled) return null;
    try {
      final response = await _dio.get(ApiConst.publicStats).timeout(const Duration(seconds: 8));
      final data = ApiEnvelope.dataMap(response.data);
      final providers = jsonInt(data['providers_count']);
      if (providers <= 0) return null;
      return (
        providers: providers,
        orders: jsonInt(data['orders_count']),
        rating: jsonDouble(data['average_rating']),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Server matnli sahifasi.
class AppPage {
  final String title;
  final DateTime? updatedAt;
  final List<(String, String)> sections;

  const AppPage({required this.title, required this.updatedAt, required this.sections});
}
