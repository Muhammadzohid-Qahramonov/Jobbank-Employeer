import '../../../../src.dart';

/// Xizmat qatori: 3D ikonka, nomi, yo'nalishi va narxi
/// (dizayn: "🚿 Kran almashtirish / Santexnika ...... 150 000 so'm").
class OrderServiceRow extends StatelessWidget {
  final ServiceKind kind;
  final String title;
  final String subtitle;
  final String? price;

  /// Narx rangi (standart — `primary`).
  final Color? priceColor;
  final double iconSize;
  final double titleSize;

  const OrderServiceRow({
    super.key,
    required this.kind,
    required this.title,
    required this.subtitle,
    this.price,
    this.priceColor,
    this.iconSize = 48,
    this.titleSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      children: [
        ServiceIconBox(kind: kind, size: iconSize),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: titleSize,
                  height: 19 / 15,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (price != null) ...[
          const SizedBox(width: 10),
          Text(
            price!,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: priceColor ?? c.primary,
            ),
          ),
        ],
      ],
    );
  }
}

/// Mijoz qatori (kartalarda): bosh harflar, ism, manzil va
/// qo'ng'iroq / xarita tugmalari.
class OrderClientRow extends StatelessWidget {
  final OrderEntity order;

  const OrderClientRow({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      children: [
        InitialsAvatar(name: order.clientName, size: 30),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.clientName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.appTextTheme.labelLarge.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(
                order.address,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.appTextTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        CircleIconButton(
          icon: context.appSvgs.calling,
          color: c.success,
          size: 38,
          onTap: () => OrderActions.callClient(context, order),
        ),
        const SizedBox(width: 8),
        CircleIconButton(
          icon: context.appSvgs.map,
          color: c.primary,
          size: 38,
          onTap: () => OrderActions.openRoute(context, order),
        ),
      ],
    );
  }
}
