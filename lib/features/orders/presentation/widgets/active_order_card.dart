import '../../../../src.dart';

/// Faol buyurtma kartasi (dizayn E3.1).
class ActiveOrderCard extends StatelessWidget {
  final OrderEntity order;

  /// `true` — bosh sahifadagi ixcham ko'rinish (E2.1 "Faol buyurtma").
  final bool compact;

  const ActiveOrderCard({super.key, required this.order, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final started = order.status == OrderStatus.started;
    return AppCard(
      radius: 20,
      onTap: () => context.push(AppRoutes.orderDetailPath(order.number)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              OrderStatusPill(status: order.status),
              const Spacer(),
              Text(order.number, style: context.appTextTheme.caption.copyWith(fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 12),
          if (compact)
            Row(
              children: [
                ServiceIconBox(kind: order.kind, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.titleWithQuantity(s),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appTextTheme.titleMedium.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${order.clientShortName} · ${order.address}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appTextTheme.bodySmall.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                CircleIconButton(
                  icon: context.appSvgs.calling,
                  color: c.success,
                  size: 40,
                  onTap: () => OrderActions.callClient(context, order),
                ),
              ],
            )
          else ...[
            OrderServiceRow(
              kind: order.kind,
              title: order.titleWithQuantity(s),
              subtitle: order.kind.categoryOf(context.lang),
              price: s.money(order.price),
            ),
            const SizedBox(height: 12),
            Divider(color: c.border, height: 1),
            const SizedBox(height: 12),
            OrderClientRow(order: order),
          ],
          const SizedBox(height: 12),
          if (started && !compact)
            _StartedBar(order: order)
          else
            Row(
              children: [
                Expanded(
                  child: IconTextRow(
                    icon: context.appSvgs.timeCircle,
                    text: s.orderTime(s.orderTimeShort(order.createdAt)),
                    style: context.appTextTheme.caption.copyWith(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
                if (compact)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(s.details, style: context.appTextTheme.textNavigation.copyWith(fontSize: 13)),
                      const SizedBox(width: 2),
                      AppSvgIcon(context.appSvgs.arrowRight, size: 16, color: c.primary),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// "⏱ Ish boshlangan: 13:10 · 1 soat 05 daq" sariq bloki.
class _StartedBar extends StatelessWidget {
  final OrderEntity order;

  const _StartedBar({required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final start = order.startedAt ?? order.createdAt;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: c.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: IconTextRow(
        icon: context.appSvgs.timeCircle,
        iconColor: c.warning,
        text: s.workStartedAt(s.hm(start), s.durationShort(DateTime.now().difference(start))),
        style: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: c.warning,
        ),
      ),
    );
  }
}
