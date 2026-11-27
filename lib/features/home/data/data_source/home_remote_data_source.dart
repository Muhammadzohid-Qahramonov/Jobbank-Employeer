import '../../../../src.dart';

abstract interface class HomeRemoteDataSource {
  Future<DashboardEntity> getDashboard();

  Future<bool> setOnline(bool online);
}

/// Bosh sahifa (E2.1 / E2.2):
/// * ko'rsatkichlar — `GET /provider/profile` (`profile.in_line`, `profile.rating`,
///   `statistics.processed_amount`, `statistics.completed_orders`);
/// * onlayn/oflayn — `POST /provider/line/toggle {in_line}`.
@LazySingleton(as: HomeRemoteDataSource)
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final Dio _dio;

  HomeRemoteDataSourceImpl(this._dio);

  /// Statik rejimda onlayn holat sessiya davomida saqlanadi.
  bool _online = true;

  @override
  Future<DashboardEntity> getDashboard() async {
    if (StaticMode.enabled) {
      await StaticMode.delay(400);
      return DashboardEntity(online: _online, todayEarnings: 420000, todayJobs: 3, rating: 4.9);
    }
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.profile);
      final data = ApiEnvelope.dataMap(response.data);
      final profile = jsonMap(data['profile']);
      final stats = jsonMap(data['statistics']);
      return DashboardEntity(
        online: jsonBool(profile['in_line']),
        todayEarnings: jsonDouble(stats['processed_amount']).round(),
        todayJobs: jsonInt(stats['completed_orders'] ?? stats['completed_count']),
        rating: jsonDouble(profile['rating'] ?? stats['average_rating']),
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
}
