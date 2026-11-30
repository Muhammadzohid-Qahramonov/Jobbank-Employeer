import '../../../../src.dart';

/// Hisobot davri (dizayn: Hafta · Oy · Yil).
enum EarningsPeriod { week, month, year }

/// Daromad so'rovi: davr yoki qo'lda tanlangan oraliq ([from] — [to]).
class EarningsQuery extends Equatable {
  final EarningsPeriod period;
  final DateTime? from;
  final DateTime? to;

  const EarningsQuery(this.period, {this.from, this.to});

  bool get isCustom => from != null && to != null;

  @override
  List<Object?> get props => [period, from, to];
}

/// Grafikdagi bitta ustun ("Pa — 410 000").
class EarningsBar extends Equatable {
  final String label;
  final int amount;

  /// Tayyor yozuv (qo'lda tanlangan oraliqda: kun yoki oy). `null` — davr
  /// bo'yicha [label] dan yasaladi.
  final String? caption;

  const EarningsBar(this.label, this.amount, {this.caption});

  @override
  List<Object?> get props => [label, amount, caption];
}

/// So'nggi tushum.
class IncomeEntity extends Equatable {
  final String orderNumber;
  final String title;
  final ServiceKind kind;
  final int amount;
  final DateTime date;

  const IncomeEntity({
    required this.orderNumber,
    required this.title,
    required this.kind,
    required this.amount,
    required this.date,
  });

  @override
  List<Object?> get props => [orderNumber, title, kind, amount, date];
}

/// Xizmat bo'yicha daromad (dizayn E6.2).
class ServiceEarningEntity extends Equatable {
  final String title;
  final ServiceKind kind;
  final int orders;
  final int amount;

  const ServiceEarningEntity({
    required this.title,
    required this.kind,
    required this.orders,
    required this.amount,
  });

  @override
  List<Object?> get props => [title, kind, orders, amount];
}

/// Davr bo'yicha daromad hisoboti (dizayn E6.1 / E6.2).
class EarningsEntity extends Equatable {
  final EarningsPeriod period;

  /// Davr boshlanishi va oxiri.
  final DateTime from;
  final DateTime to;
  final int total;

  /// O'tgan davrga nisbatan o'zgarish, %.
  final int changePercent;
  final List<EarningsBar> bars;
  final int completedOrders;
  final List<IncomeEntity> recent;
  final List<ServiceEarningEntity> byService;

  const EarningsEntity({
    required this.period,
    required this.from,
    required this.to,
    required this.total,
    required this.changePercent,
    required this.bars,
    required this.completedOrders,
    required this.recent,
    required this.byService,
  });

  /// Tanlangan oraliq bilan nusxa (dizayn E10.7 — "Davrni tanlang").
  EarningsEntity withRange(DateTime from, DateTime to) => EarningsEntity(
        period: period,
        from: from,
        to: to,
        total: total,
        changePercent: changePercent,
        bars: bars,
        completedOrders: completedOrders,
        recent: recent,
        byService: byService,
      );

  /// O'rtacha buyurtma summasi.
  int get average => completedOrders == 0 ? 0 : (total / completedOrders).round();

  /// Eng katta ustun indeksi.
  int get peakIndex {
    var index = 0;
    for (var i = 1; i < bars.length; i++) {
      if (bars[i].amount > bars[index].amount) index = i;
    }
    return index;
  }

  /// Xizmatlar bo'yicha jami summa va buyurtmalar.
  int get byServiceTotal => byService.fold(0, (sum, e) => sum + e.amount);
  int get byServiceOrders => byService.fold(0, (sum, e) => sum + e.orders);

  @override
  List<Object?> get props =>
      [period, from, to, total, changePercent, bars, completedOrders, recent, byService];
}
