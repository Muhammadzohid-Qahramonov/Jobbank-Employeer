import '../../../../src.dart';

abstract interface class WorkRemoteDataSource {
  Future<WorkSettingsEntity> getSettings();

  Future<WorkSettingsEntity> saveSettings(WorkSettingsEntity settings);
}

@LazySingleton(as: WorkRemoteDataSource)
class WorkRemoteDataSourceImpl implements WorkRemoteDataSource {
  // API ulanganda ishlatiladi (hozir statik rejim).
  // ignore: unused_field
  final Dio _dio;

  WorkRemoteDataSourceImpl(this._dio);

  /// STATIK: dizayndagi jadval (E5.1) va hudud (E5.2).
  WorkSettingsEntity _settings = const WorkSettingsEntity(
    days: [
      DaySchedule(weekday: 1),
      DaySchedule(weekday: 2),
      DaySchedule(weekday: 3),
      DaySchedule(weekday: 4),
      DaySchedule(weekday: 5, to: '17:00'),
      DaySchedule(weekday: 6, from: '10:00', to: '15:00'),
      DaySchedule(weekday: 7, enabled: false),
    ],
    districts: ['chilonzor', 'olmazor', 'shayxontohur', 'yakkasaroy'],
  );

  @override
  Future<WorkSettingsEntity> getSettings() async {
    // API: return dioGuard(() async {
    //   final schedule = await _dio.get(ApiConst.schedule);
    //   final area = await _dio.get(ApiConst.workArea);
    //   ...
    // });

    // STATIK:
    await StaticMode.delay(300);
    return _settings;
  }

  @override
  Future<WorkSettingsEntity> saveSettings(WorkSettingsEntity settings) async {
    // API: await _dio.put(ApiConst.schedule, data: {...});

    // STATIK:
    await StaticMode.delay();
    return _settings = settings;
  }
}
