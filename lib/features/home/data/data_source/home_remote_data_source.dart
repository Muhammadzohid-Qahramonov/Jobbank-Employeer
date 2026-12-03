import 'package:geolocator/geolocator.dart' show LocationAccuracy;

import '../../../../src.dart';

abstract interface class HomeRemoteDataSource {
  Future<DashboardEntity> getDashboard();

  Future<bool> setOnline(bool online);

  /// Usta joylashuvini yuboradi (tezkor arizalarda masofa uchun).
  Future<void> reportLocation();
}

/// Bosh sahifa (E2.1 / E2.2):
/// * ko'rsatkichlar — `GET /provider/dashboard` (`today_earnings`,
///   `today_completed`, `rating`, `in_line`);
/// * onlayn/oflayn — `POST /provider/line/toggle {in_line}`;
/// * joylashuv — `POST /provider/location {lat, lng}`.
@LazySingleton(as: HomeRemoteDataSource)
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final Dio _dio;
  final GeolocatorService _geo;

  HomeRemoteDataSourceImpl(this._dio, this._geo);

  /// Statik rejimda onlayn holat sessiya davomida saqlanadi.
  bool _online = true;

  @override
  Future<DashboardEntity> getDashboard() async {
    if (StaticMode.enabled) {
      await StaticMode.delay(400);
      return DashboardEntity(online: _online, todayEarnings: 420000, todayJobs: 3, rating: 4.9);
    }
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.dashboard);
      final data = ApiEnvelope.dataMap(response.data);
      final sub = jsonMap(data['subscription']);
      final active = jsonMap(data['active_order']);
      final activeId = jsonIntOrNull(active['id']);
      final hasSubscription = sub.isNotEmpty && (sub['active'] == null || jsonBool(sub['active']));
      return DashboardEntity(
        online: jsonBool(data['in_line']),
        todayEarnings: jsonDouble(data['today_earnings']).round(),
        todayJobs: jsonInt(data['today_completed']),
        rating: jsonDouble(data['rating']),
        // `subscription {active, plan_title, expires_at, days_left}` yoki `null`.
        subscriptionKnown: data.containsKey('subscription'),
        unreadMessages: jsonInt(data['unread_messages']),
        activeOrderNumber: jsonStringOrNull(active['number']) ?? (activeId == null ? null : 'JB-$activeId'),
        subscription: hasSubscription
            ? SubscriptionInfo(
                planTitle: jsonString(sub['plan_title']),
                expiresAt: jsonDate(sub['expires_at'])?.toLocal(),
                daysLeft: jsonInt(sub['days_left']),
              )
            : null,
      );
    });
  }

  @override
  Future<bool> setOnline(bool online) async {
    if (StaticMode.enabled) {
      await StaticMode.delay(250);
      return _online = online;
    }
    return dioGuard(() async {
      final response = await _dio.post(ApiConst.lineToggle, data: {'in_line': online});
      return jsonBool(ApiEnvelope.dataMap(response.data)['in_line'], online);
    });
  }

  @override
  Future<void> reportLocation() async {
    if (StaticMode.enabled) return;
    // Taqsimlash uchun ~100 m aniqlik yetarli: GPS o'rniga Wi-Fi/uyali
    // tarmoq — tezroq va telefonni qizdirmaydi.
    final position = await _geo.tryGetPosition(accuracy: LocationAccuracy.medium);
    if (position == null) return;
    await dioGuard(() async {
      final response = await _dio.post(
        ApiConst.location,
        data: {'lat': position.latitude, 'lng': position.longitude},
      );
      ApiEnvelope.ensure(response.data);
    });
  }
}
