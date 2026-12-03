import '../../../../src.dart';

/// Pastki menyudagi "Daromad" (dizayn E6.1).
class EarningsPage extends StatelessWidget {
  const EarningsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<EarningsBloc>()..add(const EarningsPeriodChanged(EarningsPeriod.week)),
      child: const _EarningsView(),
    );
  }
}

class _EarningsView extends StatelessWidget {
  const _EarningsView();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(
        title: Text(s.earnings),
        actions: [
          IconButton(
            icon: AppSvgIcon(context.appSvgs.calendar),
            onPressed: () async {
              final bloc = context.read<EarningsBloc>();
              final e = bloc.state.earnings;
              final range = await EarningsPeriodSheet.show(
                context,
                initial: e == null ? null : DateTimeRange(start: e.from, end: e.to),
              );
              if (range != null) bloc.add(EarningsRangeSelected(range.start, range.end));
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<EarningsBloc, EarningsState>(
        builder: (context, state) {
          final earnings = state.earnings;
          return AppRefresh(
            onRefresh: () => RefreshSignal.run(
              (done) => context.read<EarningsBloc>().add(EarningsRefreshed(done: done)),
            ),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 16 + bottomInset),
              children: [
                EarningsPeriodTabs(
                  value: state.period,
                  onChanged: (p) => context.read<EarningsBloc>().add(EarningsPeriodChanged(p)),
                ),
                const SizedBox(height: 14),
                if (earnings == null)
                  if (state.status == RequestStatus.failure)
                    ErrorView(
                      message: state.error ?? s.errorGeneric,
                      onRetry: () =>
                          context.read<EarningsBloc>().add(EarningsPeriodChanged(state.period)),
                    )
                  else
                    const _EarningsLoading()
                else ...[
                  EarningsTotalCard(earnings: earnings),
                  const SizedBox(height: 14),
                  EarningsChartCard(earnings: earnings),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _BigStat(
                            icon: context.appSvgs.tickSquareBold,
                            color: c.success,
                            value: s.pieces(earnings.completedOrders),
                            label: s.completedJobs,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _BigStat(
                            icon: context.appSvgs.bag,
                            color: c.warning,
                            value: formatNumber(earnings.average),
                            label: s.averageAmount,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: c.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push(AppRoutes.earningsByService),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            TintedIconBox(
                              icon: context.appSvgs.category,
                              color: c.primary,
                              background: c.surface,
                              size: 44,
                              radius: 12,
                              iconSize: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.earningsByService, style: context.appTextTheme.titleSmall),
                                  const SizedBox(height: 2),
                                  Text(s.earningsByServiceHint, style: context.appTextTheme.bodySmall),
                                ],
                              ),
                            ),
                            AppSvgIcon(context.appSvgs.arrowRight, size: 20, color: c.primary),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.recentIncomes,
                          style: context.appTextTheme.headlineSmall.copyWith(fontSize: 17),
                        ),
                      ),
                      if (earnings.recent.isNotEmpty)
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.orders),
                          child: Text(s.all, style: context.appTextTheme.textNavigation.copyWith(fontSize: 13)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    child: Column(
                      children: [
                        // Tushum yo'q — bo'sh holat (davrda bajarilgan buyurtma yo'q).
                        if (earnings.recent.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 22),
                            child: Column(
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(color: c.surfaceSecondary, shape: BoxShape.circle),
                                  child: AppSvgIcon(context.appSvgs.wallet, size: 24, color: c.hint),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  s.noRecentIncomes,
                                  textAlign: TextAlign.center,
                                  style: context.appTextTheme.titleSmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.noRecentIncomesHint,
                                  textAlign: TextAlign.center,
                                  style: context.appTextTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        for (final income in earnings.recent)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                ServiceIconBox(kind: income.kind, size: 44),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(income.title, style: context.appTextTheme.titleSmall),
                                      const SizedBox(height: 2),
                                      Text(s.dayTime(income.date), style: context.appTextTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                Text(
                                  '+${formatNumber(income.amount)}',
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: c.success,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BigStat extends StatelessWidget {
  final String icon;
  final Color color;
  final String value;
  final String label;

  const _BigStat({required this.icon, required this.color, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TintedIconBox(icon: icon, color: color, size: 36, radius: 10, iconSize: 20),
          const SizedBox(height: 12),
          Text(value, style: context.appTextTheme.headlineSmall.copyWith(fontSize: 17)),
          const SizedBox(height: 2),
          Text(label, style: context.appTextTheme.bodySmall.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

/// Daromad yuklanayotganda (dizayn E12.4) — davr tablari ostidagi skelet.
class _EarningsLoading extends StatelessWidget {
  const _EarningsLoading();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(height: 900, child: EarningsSkeleton(showTabs: false));
  }
}
