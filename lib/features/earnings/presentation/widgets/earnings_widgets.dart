import '../../../../src.dart';

/// Davr tablari: Hafta · Oy · Yil.
class EarningsPeriodTabs extends StatelessWidget {
  final EarningsPeriod value;
  final ValueChanged<EarningsPeriod> onChanged;

  const EarningsPeriodTabs({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return AppTabBar.manual(
      labels: [s.week, s.month, s.year],
      selected: value.index,
      onChanged: (i) => onChanged(EarningsPeriod.values[i]),
    );
  }
}

/// Ustun yozuvi: hafta kuni / hafta raqami / oy.
String earningsBarLabel(AppStrings s, EarningsPeriod period, EarningsBar bar) {
  final caption = bar.caption;
  if (caption != null) return caption;
  final n = int.tryParse(bar.label) ?? 0;
  return switch (period) {
    EarningsPeriod.week => s.weekdayShort(n),
    EarningsPeriod.month => s.weekNumber(n),
    EarningsPeriod.year => s.monthShort(n),
  };
}

/// Davr nomi: "9 — 15 noyabr", "Noyabr", "2026". Qo'lda tanlangan
/// oraliq (E10.7) to'liq oy / yil bo'lmasa — sanalar bilan.
String earningsRangeLabel(AppStrings s, EarningsEntity e) {
  final fullMonth = e.from.day == 1 && e.to.day == DateTime(e.from.year, e.from.month + 1, 0).day &&
      e.from.month == e.to.month && e.from.year == e.to.year;
  final fullYear = e.from.month == 1 && e.from.day == 1 && e.to.month == 12 && e.to.day == 31 &&
      e.from.year == e.to.year;
  return switch (e.period) {
    EarningsPeriod.month when fullMonth => s.monthName(e.from.month),
    EarningsPeriod.year when fullYear => '${e.from.year}',
    _ => s.dateRange(e.from, e.to),
  };
}

/// Jami daromad kartasi (ko'k gradient).
class EarningsTotalCard extends StatelessWidget {
  final EarningsEntity earnings;

  const EarningsTotalCard({super.key, required this.earnings});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final up = earnings.changePercent >= 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        gradient: AppGradients.brand(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppGradients.brandShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            earningsRangeLabel(s, earnings),
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.cFFFFFF.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              s.money(earnings.total),
              style: const TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: AppColors.cFFFFFF,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.cFFFFFF.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${up ? '↑' : '↓'} ${earnings.changePercent.abs()}%',
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cFFFFFF,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.comparedToPrevious(earnings.period),
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.cFFFFFF.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kunlik daromad grafigi (dizayn E6.1).
class EarningsChartCard extends StatelessWidget {
  final EarningsEntity earnings;

  const EarningsChartCard({super.key, required this.earnings});

  static const double _chartHeight = 140;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final bars = earnings.bars;
    final peak = earnings.peakIndex;
    final max = bars.isEmpty ? 1 : bars[peak].amount;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.chartTitle(earnings.period),
                  style: context.appTextTheme.titleMedium.copyWith(fontSize: 15),
                ),
              ),
              Text(s.thousandSum, style: context.appTextTheme.labelSmall.copyWith(color: c.hint)),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: _chartHeight + 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < bars.length; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: bars.length > 7 ? 2 : 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (i == peak)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                s.thousandShort(bars[i].amount),
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: AppTextStyles.fontFamily,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: c.primary,
                                ),
                              ),
                            ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: double.infinity,
                            height: (bars[i].amount / max * _chartHeight).clamp(6.0, _chartHeight),
                            decoration: BoxDecoration(
                              color: i == peak ? c.primary : c.primary.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(bars.length > 7 ? 6 : 10),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            earningsBarLabel(s, earnings.period, bars[i]),
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: bars.length > 7 ? 9 : 11,
                              fontWeight: i == peak ? FontWeight.w700 : FontWeight.w500,
                              color: i == peak ? c.primary : c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Xizmat bo'yicha daromad qatori (dizayn E6.2): progress chizig'i bilan.
class ServiceEarningTile extends StatelessWidget {
  final ServiceEarningEntity item;

  /// 0..1 — eng kattasiga nisbatan.
  final double ratio;
  final bool top;

  const ServiceEarningTile({super.key, required this.item, required this.ratio, this.top = false});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Row(
            children: [
              ServiceIconBox(kind: item.kind, size: 40, radius: 10),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: context.appTextTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(s.ordersCount(item.orders), style: context.appTextTheme.bodySmall),
                  ],
                ),
              ),
              Text(
                s.money(item.amount),
                style: context.appTextTheme.titleSmall.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: c.surfaceSecondary,
              color: top ? c.primary : c.primary.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
