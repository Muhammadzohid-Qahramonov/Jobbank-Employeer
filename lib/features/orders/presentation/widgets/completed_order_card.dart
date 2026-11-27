import '../../../../src.dart';

/// Bajarilgan buyurtma kartasi (dizayn E3.2): mijoz bahosi va sharhi bilan.
class CompletedOrderCard extends StatelessWidget {
  final OrderEntity order;

  const CompletedOrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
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
              Text(
                s.orderTimeShort(order.finishedAt ?? order.createdAt),
                style: context.appTextTheme.caption.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OrderServiceRow(
            kind: order.kind,
            title: order.titleWithQuantity(s),
            subtitle: '${order.kind.categoryOf(context.lang)} · ${order.number}',
            price: s.money(order.total),
            priceColor: c.textPrimary,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              InitialsAvatar(name: order.clientName, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  order.clientShortName,
                  style: context.appTextTheme.labelLarge.copyWith(fontSize: 13),
                ),
              ),
              if (order.rating != null) RatingStars(value: order.rating!, size: 15),
            ],
          ),
          if ((order.review ?? '').isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: c.surfaceSecondary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconTextRow(
                icon: context.appSvgs.message,
                text: '«${order.review}»',
                style: context.appTextTheme.caption,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
