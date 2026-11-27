import '../../../../src.dart';

/// Pastki menyudagi "Bosh sahifa" (dizayn E2.1 — onlayn, E2.2 — oflayn).
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final isDark = context.isDarkMode;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final profile = context.watch<ProfileBloc>().state.profile;
    final home = context.watch<HomeBloc>().state;
    final orders = context.watch<OrdersBloc>().state;
    final settings = context.watch<WorkSettingsBloc>().state.settings;
    final online = home.online;

    Future<void> toggle(bool value) async {
      // Oflayn bo'lishdan oldin tasdiqlatamiz (dizayn E9.1).
      if (!value) {
        final confirmed = await AppDialog.confirm(
          context,
          icon: context.appSvgs.cloudOff,
          tone: DialogTone.warning,
          title: s.goOfflineTitle,
          message: s.goOfflineText,
          confirmLabel: s.goOffline,
        );
        if (!confirmed || !context.mounted) return;
      }
      context.read<HomeBloc>().add(HomeOnlineToggled(value));
    }

    // Birinchi yuklanish — skelet (dizayn E12.1).
    final loading = orders.orders.isEmpty &&
        (orders.status == RequestStatus.loading || orders.status == RequestStatus.initial);
    final requests = orders.newRequests;
    final active = orders.active;
    const gap = SizedBox(height: 18);

    return Scaffold(
      backgroundColor: isDark ? c.background : AppColors.cEEF3FA,
      body: Stack(
        children: [
          // HeaderGlow — sahifa tepasidagi yumshoq ko'k nur.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 360,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [AppColors.c1E3A8A.withValues(alpha: 0.7), c.background.withValues(alpha: 0)]
                      : [AppColors.cCFE0FF, AppColors.cEEF3FA.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          if (loading)
            const SafeArea(bottom: false, child: HomeSkeleton())
          else
          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<HomeBloc>().add(const HomeStarted());
                final bloc = context.read<OrdersBloc>()..add(const OrdersRefreshed());
                await bloc.stream.firstWhere((st) => st.status != RequestStatus.loading);
              },
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset),
                children: [
                  HomeHeader(profile: profile),
                  gap,
                  HomeStatusCard(
                    online: online,
                    dashboard: home.dashboard,
                    onChanged: toggle,
                  ),
                  gap,
                  if (!online) ...[
                    TodayScheduleCard(
                      schedule: settings.todayRange,
                      districts: settings.districts.length,
                    ),
                    gap,
                    HomeEmptyCard(title: s.noActiveOrders, subtitle: s.noActiveOrdersHint),
                    gap,
                  ] else ...[
                    if (requests.isNotEmpty) ...[
                      HomeSectionHeader(
                        title: s.newRequests,
                        count: requests.length,
                        onSeeAll: () => context.go(AppRoutes.orders),
                      ),
                      gap,
                      for (final order in requests) ...[
                        NewRequestCard(order: order),
                        gap,
                      ],
                    ],
                    HomeSectionHeader(
                      title: s.activeOrder,
                      onSeeAll: active.isEmpty ? null : () => context.go(AppRoutes.orders),
                    ),
                    gap,
                    if (active.isNotEmpty)
                      HomeActiveOrderCard(order: active.first)
                    else
                      HomeEmptyCard(title: s.noActiveOrders, subtitle: s.waitingRequestsHint),
                    gap,
                  ],
                  HomeSectionHeader(title: s.quickActions),
                  gap,
                  const HomeQuickActions(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
