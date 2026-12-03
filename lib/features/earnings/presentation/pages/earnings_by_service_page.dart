import '../../../../src.dart';

/// "Xizmatlar bo'yicha" daromad (dizayn E6.2).
class EarningsByServicePage extends StatelessWidget {
  const EarningsByServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<EarningsBloc>()..add(const EarningsPeriodChanged(EarningsPeriod.month)),
      child: const _ByServiceView(),
    );
  }
}

class _ByServiceView extends StatelessWidget {
  const _ByServiceView();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(title: Text(s.byServicesTitle)),
      body: BlocBuilder<EarningsBloc, EarningsState>(
        builder: (context, state) {
          final earnings = state.earnings;
          final items = [...?earnings?.byService]..sort((a, b) => b.amount.compareTo(a.amount));
          final max = items.isEmpty ? 1 : items.first.amount;
          return AppRefresh(
            onRefresh: () => RefreshSignal.run(
              (done) => context.read<EarningsBloc>().add(EarningsRefreshed(done: done)),
            ),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 24),
              children: [
                EarningsPeriodTabs(
                  value: state.period,
                  onChanged: (p) => context.read<EarningsBloc>().add(EarningsPeriodChanged(p)),
                ),
                const SizedBox(height: 14),
                if (earnings == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.periodTotal(earningsRangeLabel(s, earnings)),
                                style: context.appTextTheme.caption.copyWith(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  s.money(earnings.byServiceTotal),
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: c.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              s.orders,
                              style: context.appTextTheme.caption.copyWith(fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.pieces(earnings.byServiceOrders),
                              style: context.appTextTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Column(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          ServiceEarningTile(
                            item: items[i],
                            ratio: items[i].amount / max,
                            top: i == 0,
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
