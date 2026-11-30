import '../../../../src.dart';

abstract interface class EarningsRemoteDataSource {
  Future<EarningsEntity> getEarnings(EarningsQuery query);
}

/// Daromad (E6.1 / E6.2) — `GET /provider/earnings?period=week|month|year|custom`.
@LazySingleton(as: EarningsRemoteDataSource)
class EarningsRemoteDataSourceImpl implements EarningsRemoteDataSource {
  final Dio _dio;

  EarningsRemoteDataSourceImpl(this._dio);

  static String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<EarningsEntity> getEarnings(EarningsQuery query) async {
    if (StaticMode.enabled) {
      await StaticMode.delay(400);
      final data = _static(query.period);
      return query.isCustom ? data.withRange(query.from!, query.to!) : data;
    }
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.earnings,
        queryParameters: {
          'period': query.isCustom ? 'custom' : query.period.name,
          if (query.isCustom) 'from': _date(query.from!),
          if (query.isCustom) 'to': _date(query.to!),
        },
      );
      return _fromJson(query, ApiEnvelope.dataMap(response.data));
    });
  }

  static EarningsEntity _fromJson(EarningsQuery query, Map<String, dynamic> data) {
    final s = AppStrings(AppLocale.current);
    final now = DateTime.now();
    final rawBars = [for (final b in jsonList(data['bars'])) jsonMap(b)];
    // Qo'lda tanlangan oraliqda server kunlar (≤ 31) yoki oylar bo'yicha qaytaradi.
    final byMonth = query.isCustom && query.to!.difference(query.from!).inDays > 31;
    return EarningsEntity(
      period: query.period,
      from: jsonDate(data['from']) ?? query.from ?? now,
      to: jsonDate(data['to']) ?? query.to ?? now,
      total: jsonDouble(data['total']).round(),
      changePercent: jsonDoubleOrNull(data['change_percent'])?.round() ?? 0,
      bars: [
        for (final b in rawBars)
          EarningsBar(
            jsonString(b['label']),
            jsonDouble(b['amount']).round(),
            caption: !query.isCustom
                ? null
                : switch (jsonDate(b['date'])) {
                    final date? => byMonth ? s.monthShort(date.month) : '${date.day}',
                    null => jsonString(b['label']),
                  },
          ),
      ],
      completedOrders: jsonInt(data['completed_orders']),
      recent: [
        for (final item in jsonList(data['recent']))
          if (jsonMap(item) case final r)
            IncomeEntity(
              orderNumber: 'JB-${jsonInt(r['order_id'])}',
              title: jsonString(r['title']),
              kind: CatalogResolver.kindOf(r['category']),
              amount: jsonDouble(r['amount']).round(),
              date: jsonDate(r['completed_at'])?.toLocal() ?? now,
            ),
      ],
      byService: [
        for (final item in jsonList(data['by_service']))
          if (jsonMap(item) case final r)
            ServiceEarningEntity(
              title: jsonString(r['title']),
              kind: CatalogResolver.kindOf(r['category']),
              orders: jsonInt(r['orders']),
              amount: jsonDouble(r['amount']).round(),
            ),
      ],
    );
  }

  static DateTime _day(int offset, [int hour = 0, int minute = 0]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset, hour, minute);
  }

  static EarningsEntity _static(EarningsPeriod period) {
    final now = DateTime.now();
    final recent = [
      IncomeEntity(
        orderNumber: 'JB-2477',
        title: "Unitaz o'rnatish",
        kind: ServiceKind.plumbing,
        amount: 145000,
        date: _day(0, 14, 22),
      ),
      IncomeEntity(
        orderNumber: 'JB-2466',
        title: 'Smesitel almashtirish',
        kind: ServiceKind.plumbing,
        amount: 120000,
        date: _day(0, 11, 40),
      ),
      IncomeEntity(
        orderNumber: 'JB-2459',
        title: "Lyustra o'rnatish",
        kind: ServiceKind.electrical,
        amount: 200000,
        date: _day(-1, 18, 20),
      ),
    ];

    switch (period) {
      case EarningsPeriod.week:
        final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
        return EarningsEntity(
          period: period,
          from: monday,
          to: monday.add(const Duration(days: 6)),
          total: 1860000,
          changePercent: 12,
          bars: const [
            EarningsBar('1', 170000),
            EarningsBar('2', 300000),
            EarningsBar('3', 225000),
            EarningsBar('4', 410000),
            EarningsBar('5', 275000),
            EarningsBar('6', 245000),
            EarningsBar('7', 150000),
          ],
          completedOrders: 14,
          recent: recent,
          byService: const [
            ServiceEarningEntity(title: 'Kran almashtirish', kind: ServiceKind.plumbing, orders: 4, amount: 600000),
            ServiceEarningEntity(title: "Unitaz o'rnatish", kind: ServiceKind.plumbing, orders: 3, amount: 445000),
            ServiceEarningEntity(title: "Lyustra o'rnatish", kind: ServiceKind.electrical, orders: 2, amount: 400000),
            ServiceEarningEntity(title: "Rozetka o'rnatish", kind: ServiceKind.electrical, orders: 3, amount: 270000),
            ServiceEarningEntity(title: 'Smesitel almashtirish', kind: ServiceKind.plumbing, orders: 2, amount: 145000),
          ],
        );
      case EarningsPeriod.month:
        return EarningsEntity(
          period: period,
          from: DateTime(now.year, now.month),
          to: DateTime(now.year, now.month + 1, 0),
          total: 6630000,
          changePercent: 8,
          bars: const [
            EarningsBar('1', 1420000),
            EarningsBar('2', 1750000),
            EarningsBar('3', 1600000),
            EarningsBar('4', 1860000),
          ],
          completedOrders: 48,
          recent: recent,
          byService: const [
            ServiceEarningEntity(title: 'Kran almashtirish', kind: ServiceKind.plumbing, orders: 14, amount: 2100000),
            ServiceEarningEntity(title: "Unitaz o'rnatish", kind: ServiceKind.plumbing, orders: 9, amount: 1305000),
            ServiceEarningEntity(title: "Rozetka o'rnatish", kind: ServiceKind.electrical, orders: 11, amount: 990000),
            ServiceEarningEntity(title: "Lyustra o'rnatish", kind: ServiceKind.electrical, orders: 5, amount: 1000000),
            ServiceEarningEntity(title: 'Kanalizatsiyani tozalash', kind: ServiceKind.plumbing, orders: 6, amount: 735000),
            ServiceEarningEntity(title: "Suv isitgich o'rnatish", kind: ServiceKind.plumbing, orders: 3, amount: 500000),
          ],
        );
      case EarningsPeriod.year:
        return EarningsEntity(
          period: period,
          from: DateTime(now.year),
          to: DateTime(now.year, 12, 31),
          total: 58400000,
          changePercent: 23,
          bars: const [
            EarningsBar('1', 3900000),
            EarningsBar('2', 4100000),
            EarningsBar('3', 4800000),
            EarningsBar('4', 5200000),
            EarningsBar('5', 5600000),
            EarningsBar('6', 5100000),
            EarningsBar('7', 4700000),
            EarningsBar('8', 5300000),
            EarningsBar('9', 6000000),
            EarningsBar('10', 6400000),
            EarningsBar('11', 6630000),
            EarningsBar('12', 670000),
          ],
          completedOrders: 412,
          recent: recent,
          byService: const [
            ServiceEarningEntity(title: 'Kran almashtirish', kind: ServiceKind.plumbing, orders: 118, amount: 17700000),
            ServiceEarningEntity(title: "Unitaz o'rnatish", kind: ServiceKind.plumbing, orders: 86, amount: 12400000),
            ServiceEarningEntity(title: "Rozetka o'rnatish", kind: ServiceKind.electrical, orders: 97, amount: 8730000),
            ServiceEarningEntity(title: "Lyustra o'rnatish", kind: ServiceKind.electrical, orders: 41, amount: 8200000),
            ServiceEarningEntity(title: 'Kanalizatsiyani tozalash', kind: ServiceKind.plumbing, orders: 46, amount: 6370000),
            ServiceEarningEntity(title: "Suv isitgich o'rnatish", kind: ServiceKind.plumbing, orders: 24, amount: 5000000),
          ],
        );
    }
  }
}
