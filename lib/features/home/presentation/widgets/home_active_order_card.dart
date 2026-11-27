import '../../../../src.dart';

/// Bosh sahifadagi "Faol buyurtma" kartasi (dizayn E2.1 `ActiveOrderCard`):
/// holat · raqam, sarlavha, 3 bosqichli progress, mijoz va yo'nalish tugmasi,
/// "Qo'ng'iroq" / "Chat" tugmalari va buyurtma vaqti.
class HomeActiveOrderCard extends StatelessWidget {
  final OrderEntity order;

  const HomeActiveOrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final step = order.status.step;
    final small = TextStyle(
      fontFamily: AppTextStyles.fontFamily,
      fontSize: 12,
      height: 15 / 12,
      fontWeight: FontWeight.w500,
      color: c.textSecondary,
    );
    return HomeCard(
      onTap: () => context.push(AppRoutes.orderDetailPath(order.number)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: c.primaryLight,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      order.status.labelOf(s),
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 11,
                        height: 13 / 11,
                        fontWeight: FontWeight.w700,
                        color: c.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                order.number,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: c.hint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            order.titleWithQuantity(s),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 16,
              height: 20 / 16,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (i, label) in [s.statusAssigned, s.statusStarted, s.statusCompleted].indexed) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 5,
                        decoration: BoxDecoration(
                          color: i <= step ? c.primary : c.border,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 10,
                          height: 12 / 10,
                          fontWeight: i == step ? FontWeight.w600 : FontWeight.w500,
                          color: i == step ? c.textPrimary : c.hint,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: AppColors.cFB923C, shape: BoxShape.circle),
                child: Text(
                  InitialsAvatar.initialsOf(order.clientName),
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cFFFFFF,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.clientName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 14,
                        height: 17 / 14,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(order.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Material(
                color: c.primaryLight,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => OrderActions.openRoute(context, order),
                  child: SizedBox.square(
                    dimension: 42,
                    child: Center(
                      child: AppSvgIcon(context.appSvgs.navigation, size: 19, color: c.primary),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CardButton(
                  label: s.call,
                  icon: context.appSvgs.phoneLine,
                  background: c.primary,
                  foreground: AppColors.cFFFFFF,
                  onTap: () => OrderActions.callClient(context, order),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CardButton(
                  label: s.chat,
                  icon: context.appSvgs.messageCircle,
                  background: c.primaryLight,
                  foreground: c.primary,
                  onTap: () => context.push(AppRoutes.orderChatPath(order.number)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppSvgIcon(context.appSvgs.clock, size: 14, color: c.textSecondary),
              const SizedBox(width: 5),
              Text(s.orderTimeShort(order.createdAt), style: small),
            ],
          ),
        ],
      ),
    );
  }
}
