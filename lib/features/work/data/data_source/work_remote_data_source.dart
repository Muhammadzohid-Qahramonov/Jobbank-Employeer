import '../../../../src.dart';

abstract interface class WorkRemoteDataSource {
  Future<WorkSettingsEntity> getSettings();

  Future<WorkSettingsEntity> saveSettings(WorkSettingsEntity settings);
}

/// Ish jadvali (E5.1) va ish hududi (E5.2) — mobil API:
/// `GET|PUT /provider/schedule`, `GET|PUT /provider/work-area`.
///
/// Tumanlar ilovada lokal slug'lar ([Districts]) bilan saqlanadi va server ID
/// lariga [CatalogResolver] orqali (nom bo'yicha) moslanadi.
@LazySingleton(as: WorkRemoteDataSource)
class WorkRemoteDataSourceImpl implements WorkRemoteDataSource {
  final Dio _dio;
  final CatalogResolver _catalog;

  WorkRemoteDataSourceImpl(this._dio, this._catalog);

  /// STATIK: dizayndagi jadval (E5.1) va hudud (E5.2). API rejimida — oxirgi
  /// yuklangan sozlamalar.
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

  /// `PUT /provider/schedule` tanasi (ro'yxatdan o'tishda ham ishlatiladi).
  static Map<String, dynamic> scheduleJson(WorkSettingsEntity settings) => {
        'days': [
          for (final day in settings.days)
            {'weekday': day.weekday, 'enabled': day.enabled, 'from': day.from, 'to': day.to},
        ],
        'lunch_break': settings.lunchBreak,
        'lunch_from': settings.lunchFrom,
        'lunch_to': settings.lunchTo,
        'auto_online': settings.autoOnline,
      };

  static String _time(dynamic value, String fallback) {
    final text = jsonString(value);
    return text.length >= 5 ? text.substring(0, 5) : fallback;
  }

  @override
  Future<WorkSettingsEntity> getSettings() async {
    if (StaticMode.enabled) {
      await StaticMode.delay(300);
      return _settings;
    }
    return dioGuard(() async {
      final responses = await Future.wait([_dio.get(ApiConst.schedule), _dio.get(ApiConst.workArea)]);
      final schedule = ApiEnvelope.dataMap(responses[0].data);
      final area = ApiEnvelope.dataMap(responses[1].data);
      final byDay = {
        for (final item in jsonList(schedule['days'])) jsonInt(jsonMap(item)['weekday']): jsonMap(item),
      };
      final days = [
        for (var weekday = 1; weekday <= 7; weekday++)
          if (byDay[weekday] case final day?)
            DaySchedule(
              weekday: weekday,
              enabled: jsonBool(day['enabled']),
              from: _time(day['from'], '09:00'),
              to: _time(day['to'], '18:00'),
            )
          else
            WorkSettingsEntity.defaultDays[weekday - 1],
      ];
      final districts = <String>[
        for (final d in jsonList(area['districts']))
          if (CatalogResolver.districtSlugOf(d) case final slug?) slug,
      ];
      return _settings = WorkSettingsEntity(
        days: days,
        autoOnline: jsonBool(schedule['auto_online'], true),
        lunchBreak: jsonBool(schedule['lunch_break']),
        lunchFrom: _time(schedule['lunch_from'], '13:00'),
        lunchTo: _time(schedule['lunch_to'], '14:00'),
        districts: districts,
      );
    });
  }

  /// O'zgargan qismni saqlaydi: jadval va/yoki hudud.
  @override
  Future<WorkSettingsEntity> saveSettings(WorkSettingsEntity settings) async {
    if (StaticMode.enabled) {
      await StaticMode.delay();
      return _settings = settings;
    }
    final previous = _settings;
    return dioGuard(() async {
      final scheduleChanged = !listEquals(settings.days, previous.days) ||
          settings.autoOnline != previous.autoOnline ||
          settings.lunchBreak != previous.lunchBreak ||
          settings.lunchFrom != previous.lunchFrom ||
          settings.lunchTo != previous.lunchTo;
      if (scheduleChanged) {
        final response = await _dio.put(ApiConst.schedule, data: scheduleJson(settings));
        ApiEnvelope.ensure(response.data);
      }
      if (!listEquals(settings.districts, previous.districts)) {
        final regionId = await _catalog.tashkentId();
        final districtIds = await _catalog.districtIdsOf(settings.districts);
        if (regionId == null || districtIds.isEmpty) {
          throw const ServerException("Tumanlar ro'yxati serverda topilmadi. Qayta urinib ko'ring.");
        }
        final response = await _dio.put(
          ApiConst.workArea,
          data: {'region_id': regionId, 'district_ids': districtIds},
        );
        ApiEnvelope.ensure(response.data);
      }
      return _settings = settings;
    });
  }
}
