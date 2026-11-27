import '../../../../src.dart';

abstract interface class EarningsRemoteDataSource {
  Future<EarningsEntity> getEarnings(EarningsPeriod period);
}

/// Daromad (E6.1 / E6.2). API'da alohida daromad endpointi yo'q — hisobot
/// bajarilgan buyurtmalardan (`GET /provider/orders?status=done`,
/// `final_price` yoki xizmat narxi) hisoblanadi.
@LazySingleton(as: EarningsRemoteDataSource)
class EarningsRemoteDataSourceImpl implements EarningsRemoteDataSource {
  final Dio _dio;

  EarningsRemoteDataSourceImpl(this._dio);

  @override
  Future<EarningsEntity> getEarnings(EarningsPeriod period) async {
    if (StaticMode.enabled) {
      await StaticMode.delay(400);
      return _static(period);
    }
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.orders,
        queryParameters: {'status': 'done', 'per_page': 300, 'page': 1},
      );
      final orders = [
        for (final json in ApiEnvelope.list(response.data, 'orders')) OrdersRemoteDataSourceImpl.fromJson(json),
      ];
      return _compute(period, orders);
    });
  }

  /// Bajarilgan buyurtmalardan davr hisoboti.
  static EarningsEntity _compute(EarningsPeriod period, List<OrderEntity> orders) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final DateTime from;
    final DateTime to;
    final DateTime prevFrom;
    final int barsCount;
    switch (period) {
      case EarningsPeriod.week:
        from = today.subtract(Duration(days: today.weekday - 1));
        to = from.add(const Duration(days: 7));
        prevFrom = from.subtract(const Duration(days: 7));
        barsCount = 7;
      case EarningsPeriod.month:
        from = DateTime(now.year, now.month);
        to = DateTime(now.year, now.month + 1);
        prevFrom = DateTime(now.year, now.month - 1);
        barsCount = 4;
      case EarningsPeriod.year:
        from = DateTime(now.year);
        to = DateTime(now.year + 1);
        prevFrom = DateTime(now.year - 1);
        barsCount = 12;
    }

    int barOf(DateTime d) => switch (period) {
          EarningsPeriod.week => d.weekday - 1,
          EarningsPeriod.month => ((d.day - 1) ~/ 7).clamp(0, 3).toInt(),
          EarningsPeriod.year => d.month - 1,
        };

    final amounts = List<int>.filled(barsCount, 0);
    final inPeriod = <IncomeEntity>[];
    final byService = <String, ServiceEarningEntity>{};
    var prevTotal = 0;
    for (final order in orders) {
      final date = order.finishedAt ?? order.createdAt;
      final amount = order.total;
      if (!date.isBefore(prevFrom) && date.isBefore(from)) prevTotal += amount;
      if (date.isBefore(from) || !date.isBefore(to)) continue;
      amounts[barOf(date)] += amount;
      inPeriod.add(IncomeEntity(
        orderNumber: order.number,
        title: order.serviceTitle,
        kind: order.kind,
        amount: amount,
        date: date,
      ));
      final current = byService[order.serviceTitle];
      byService[order.serviceTitle] = ServiceEarningEntity(
        title: order.serviceTitle,
        kind: order.kind,
        orders: (current?.orders ?? 0) + 1,
        amount: (current?.amount ?? 0) + amount,
      );
    }
    inPeriod.sort((a, b) => b.date.compareTo(a.date));
    final total = amounts.fold(0, (sum, a) => sum + a);
    return EarningsEntity(
      period: period,
      from: from,
      to: to.subtract(const Duration(days: 1)),
      total: total,
      changePercent: prevTotal == 0 ? 0 : (((total - prevTotal) / prevTotal) * 100).round(),
      bars: [for (var i = 0; i < barsCount; i++) EarningsBar('${i + 1}', amounts[i])],
      completedOrders: inPeriod.length,
      recent: inPeriod.take(10).toList(),
      byService: byService.values.toList()..sort((a, b) => b.amount.compareTo(a.amount)),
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
