import '../../../../src.dart';

/// Davr filtri ("Bajarilgan" tabida).
enum OrdersPeriod { today, week, month, all }

/// Pastki menyudagi "Buyurtmalar" tabi (dizayn E3.1, E3.2):
/// Yangi · Faol · Bajarilgan.
class OrdersPage extends StatefulWidget {
  /// 0 — Yangi, 1 — Faol, 2 — Bajarilgan.
  final int initialTab;

  const OrdersPage({super.key, this.initialTab = 1});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late int _tab = widget.initialTab;
  OrdersPeriod _period = OrdersPeriod.week;
  bool _searching = false;
  String _query = '';

  bool _matches(OrderEntity o) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return o.serviceTitle.toLowerCase().contains(q) ||
        o.number.toLowerCase().contains(q) ||
        o.clientName.toLowerCase().contains(q) ||
        o.address.toLowerCase().contains(q);
  }

  bool _inPeriod(OrderEntity o) {
    final date = o.finishedAt ?? o.createdAt;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return switch (_period) {
      OrdersPeriod.today => !date.isBefore(today),
      OrdersPeriod.week => !date.isBefore(today.subtract(Duration(days: now.weekday - 1))),
      OrdersPeriod.month => !date.isBefore(DateTime(now.year, now.month)),
      OrdersPeriod.all => true,
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(
        title: Text(s.orders),
        // Qidiruv — chapda (shisha doira), xabarlar — o'ngda (shisha kapsula).
        leading: IconButton(
          tooltip: s.search,
          // Lupa ⇄ ✕ — aylanib almashadi.
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) => RotationTransition(
              turns: Tween(begin: 0.75, end: 1.0).animate(animation),
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: AppSvgIcon(
              _searching ? context.appSvgs.closeSmall : context.appSvgs.search,
              key: ValueKey(_searching),
            ),
          ),
          onPressed: () => setState(() {
            _searching = !_searching;
            _query = '';
          }),
        ),
        actions: [
          // Suhbatlar ro'yxati (mijozlar bilan chatlar).
          // Chatdagi o'qilmagan xabarlar (Xabarlar ro'yxatidagi
          // `unread_count` lar yig'indisi) — ChatUnreadBloc.
          BlocSelector<ChatUnreadBloc, ChatUnreadState, int>(
            selector: (state) => state.total,
            builder: (context, unread) => IconButton(
              tooltip: s.chats,
              icon: Badge(
                isLabelVisible: unread > 0,
                label: Text(unread > 99 ? '99+' : '$unread'),
                child: AppSvgIcon(context.appSvgs.chat),
              ),
              onPressed: () async {
                final bloc = context.read<ChatUnreadBloc>();
                await context.push(AppRoutes.chats);
                bloc.add(const ChatUnreadRefreshed());
              },
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) {
          if (state.status == RequestStatus.loading && state.orders.isEmpty) {
            return const BelowAppBar(child: OrdersSkeleton());
          }
          if (state.status == RequestStatus.failure && state.orders.isEmpty) {
            return BelowAppBar(
              child: ErrorView(
                message: state.error ?? s.errorGeneric,
                onRetry: () => context.read<OrdersBloc>().add(const OrdersRefreshed()),
              ),
            );
          }

          final newRequests = state.newRequests.where(_matches).toList();
          final active = state.active.where(_matches).toList();
          final completed = state.completed.where(_matches).where(_inPeriod).toList();

          final children = <Widget>[
            AppTabBar.manual(
              labels: [
                s.newTab(state.newRequests.length),
                s.activeTab(state.active.length),
                s.completedTab,
              ],
              selected: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
            // Qidiruv maydoni silliq chiqadi va yopiladi: balandlik o'sadi,
            // maydon tepadan sirpanib, shaffoflikdan chiqadi.
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, -0.35), end: Offset.zero).animate(animation),
                    child: child,
                  ),
                ),
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topCenter,
                  children: [...previous, if (current != null) current],
                ),
                child: _searching
                    ? Padding(
                        key: const ValueKey('search'),
                        padding: const EdgeInsets.only(top: 12),
                        child: TextField(
                          autofocus: true,
                          onChanged: (v) => setState(() => _query = v),
                          style: AppTextField.inputStyle(context),
                          decoration: InputDecoration(
                            hintText: s.searchOrdersHint,
                            prefixIcon: AppSvgIcon(context.appSvgs.search, size: 20),
                          ),
                        ),
                      )
                    : const SizedBox(key: ValueKey('none'), width: double.infinity),
              ),
            ),
            const SizedBox(height: 12),
          ];

          switch (_tab) {
            case 0:
              children.addAll(_list(newRequests, (o) => NewRequestCard(order: o)));
            case 1:
              children.addAll(_list(active, (o) => ActiveOrderCard(order: o)));
            default:
              children.add(_PeriodChips(
                value: _period,
                onChanged: (p) => setState(() => _period = p),
              ));
              children.add(const SizedBox(height: 12));
              if (completed.isNotEmpty) {
                children.add(_CompletedSummary(period: _period, orders: completed));
                children.add(const SizedBox(height: 12));
              }
              children.addAll(_list(completed, (o) => CompletedOrderCard(order: o)));
          }

          return AppRefresh(
            onRefresh: () => RefreshSignal.run(
              (done) => context.read<OrdersBloc>().add(OrdersRefreshed(silent: true, done: done)),
            ),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 16 + bottomInset),
              children: children,
            ),
          );
        },
      ),
    );
  }

  List<Widget> _list(List<OrderEntity> orders, Widget Function(OrderEntity) item) {
    if (orders.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: 40),
          child: EmptyView(
            icon: context.appSvgs.document,
            title: context.s.ordersEmpty,
            subtitle: context.s.ordersEmptyHint,
          ),
        ),
      ];
    }
    return [
      for (final order in orders) ...[
        item(order),
        const SizedBox(height: 12),
      ],
    ];
  }
}

class _PeriodChips extends StatelessWidget {
  final OrdersPeriod value;
  final ValueChanged<OrdersPeriod> onChanged;

  const _PeriodChips({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final labels = {
      OrdersPeriod.today: s.today,
      OrdersPeriod.week: s.thisWeek,
      OrdersPeriod.month: s.thisMonth,
      OrdersPeriod.all: s.allTime,
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final entry in labels.entries) ...[
            AppChip(
              label: entry.value,
              selected: entry.key == value,
              onTap: () => onChanged(entry.key),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

/// "✓ Bu hafta 14 ta buyurtma ...... 1 860 000 so'm".
class _CompletedSummary extends StatelessWidget {
  final OrdersPeriod period;
  final List<OrderEntity> orders;

  const _CompletedSummary({required this.period, required this.orders});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final total = orders.fold<int>(0, (sum, o) => sum + o.total);
    final label = switch (period) {
      OrdersPeriod.today => s.today,
      OrdersPeriod.week => s.thisWeek,
      OrdersPeriod.month => s.thisMonth,
      OrdersPeriod.all => s.allTime,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: c.success.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          AppSvgIcon(context.appSvgs.tickSquareBold, size: 20, color: c.success),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              s.periodOrders(label, orders.length),
              style: context.appTextTheme.titleSmall.copyWith(fontSize: 13),
            ),
          ),
          Text(
            s.money(total),
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: c.success,
            ),
          ),
        ],
      ),
    );
  }
}
