import '../../../../src.dart';

/// Buyurtma tafsiloti (dizayn E3.3 — biriktirilgan, E3.4 — ish boshlangan).
class OrderDetailPage extends StatelessWidget {
  final String number;

  const OrderDetailPage({super.key, required this.number});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return BlocBuilder<OrdersBloc, OrdersState>(
      // Faqat shu buyurtma, uning "band" holati yoki (topilmagan bo'lsa)
      // yuklanish holati o'zgarganda — sahifa va xarita behuda qayta qurilmaydi.
      buildWhen: (a, b) =>
          a.byNumber(number) != b.byNumber(number) ||
          a.isBusy(number) != b.isBusy(number) ||
          (b.byNumber(number) == null && a.status != b.status),
      builder: (context, state) {
        final order = state.byNumber(number);
        if (order == null) {
          if (state.status == RequestStatus.loading || state.status == RequestStatus.initial) {
            return Scaffold(
              extendBodyBehindAppBar: true,
              appBar: UstaAppBar(title: Text(number)),
              body: const BelowAppBar(child: OrderDetailSkeleton()),
            );
          }
          return const NotFoundPage();
        }
        final busy = state.isBusy(number);
        final started = order.status == OrderStatus.started;

        final cards = <Widget>[
          OrderStatusCard(order: order),
          if (started) ...[
            WorkTimerCard(startedAt: order.startedAt ?? DateTime.now()),
            OrderServiceCard(order: order, withAddress: true),
            OrderClientCard(order: order),
          ] else ...[
            if (order.status != OrderStatus.completed) ...[
              OrderClientCard(order: order),
              OrderAddressCard(order: order),
            ],
            OrderServiceCard(order: order),
            if (order.status == OrderStatus.completed) ...[
              _ResultCard(order: order),
              OrderClientCard(order: order),
            ],
          ],
        ];

        Widget? bottom;
        switch (order.status) {
          case OrderStatus.assigned:
            bottom = AppButton(
              label: s.startWork,
              icon: context.appSvgs.lightning,
              expand: true,
              height: 52,
              loading: busy,
              onPressed: () => OrderActions.startWork(context, order),
            );
          case OrderStatus.started:
            bottom = AppButton(
              label: s.finishWork,
              icon: context.appSvgs.check,
              expand: true,
              height: 52,
              onPressed: () => context.push(AppRoutes.orderFinishPath(number)),
            );
          case OrderStatus.newRequest:
            bottom = Row(
              children: [
                Expanded(
                  child: AppButton.outline(
                    label: s.reject,
                    height: 52,
                    onPressed: busy
                        ? null
                        : () async {
                            final rejected = await OrderActions.reject(context, order);
                            if (rejected && context.mounted) context.pop();
                          },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: s.accept,
                    icon: context.appSvgs.check,
                    height: 52,
                    loading: busy,
                    onPressed: () => context.read<OrdersBloc>().add(OrderAccepted(number)),
                  ),
                ),
              ],
            );
          case OrderStatus.completed:
          case OrderStatus.cancelled:
            bottom = null;
        }

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: UstaAppBar(
            title: Text(order.number),
            actions: [
              IconButton(
                icon: AppSvgIcon(context.appSvgs.moreCircle),
                onPressed: () => OrderActions.showMore(context, order),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: AppRefresh(
            onRefresh: () => RefreshSignal.run(
              (done) => context.read<OrdersBloc>().add(OrdersRefreshed(silent: true, done: done)),
            ),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 24),
              itemCount: cards.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => cards[i],
            ),
          ),
          bottomNavigationBar: bottom == null ? null : BottomActionBar(child: bottom),
        );
      },
    );
  }
}

/// Bajarilgan buyurtma natijasi: olingan summa, ish vaqti, baho.
class _ResultCard extends StatelessWidget {
  final OrderEntity order;

  const _ResultCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final duration = order.workDuration;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardLabel(s.result),
          const SizedBox(height: 12),
          KeyValueRow(label: s.receivedAmount, value: s.money(order.total), valueColor: c.success),
          if (duration != null) ...[
            const SizedBox(height: 10),
            KeyValueRow(label: s.workTime, value: s.durationText(duration)),
          ],
          if (order.rating != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.clientRating,
                    style: context.appTextTheme.bodyMedium.copyWith(
                      color: c.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                RatingStars(value: order.rating!, size: 16),
              ],
            ),
          ],
          if ((order.review ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('«${order.review}»', style: context.appTextTheme.caption.copyWith(fontSize: 13)),
          ],
        ],
      ),
    );
  }
}
