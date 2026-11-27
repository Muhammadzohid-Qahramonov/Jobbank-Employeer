import '../../../../src.dart';

/// Yangi so'rov kartasi (dizayn E2.1 `RequestCard`, `RequestCard/Tezkor`).
///
/// Tezkor so'rovda — qizil hoshiya, tepada "TEZKOR BUYURTMA" banneri va
/// 1 daqiqalik aylana taymer; oddiy so'rovda — "Yangi so'rov" yorlig'i va vaqt.
class NewRequestCard extends StatelessWidget {
  final OrderEntity order;

  const NewRequestCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final quick = order.isQuick;
    final red = context.isDarkMode ? c.danger : AppColors.cDC2626;
    final busy = context.select<OrdersBloc, bool>((b) => b.state.isBusy(order.number));
    final meta = TextStyle(
      fontFamily: AppTextStyles.fontFamily,
      fontSize: 12,
      height: 15 / 12,
      fontWeight: FontWeight.w500,
      color: c.textSecondary,
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CategoryIconBox(kind: order.kind),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  const SizedBox(height: 3),
                  Text(order.kind.categoryOf(context.lang), style: meta),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              s.money(order.price),
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 16,
                height: 20 / 16,
                fontWeight: FontWeight.w700,
                color: c.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Flexible(
              child: _Meta(
                icon: context.appSvgs.mapPin,
                text: order.areaWithDistance(s),
                style: meta,
              ),
            ),
            const SizedBox(width: 14),
            _Meta(
              icon: order.scheduledAt == null ? context.appSvgs.clock : context.appSvgs.calendarLine,
              text: order.scheduledAt == null ? s.now : s.dayTime(order.scheduledAt!),
              style: meta,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: CardButton(
                label: s.reject,
                background: context.isDarkMode ? c.surfaceSecondary : AppColors.cF3F4F6,
                foreground: c.textPrimary,
                weight: FontWeight.w600,
                onTap: busy ? null : () => OrderActions.reject(context, order),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CardButton(
                label: s.accept,
                icon: context.appSvgs.check,
                background: quick ? red : c.primary,
                foreground: AppColors.cFFFFFF,
                loading: busy,
                onTap: busy ? null : () => OrderActions.accept(context, order),
              ),
            ),
          ],
        ),
      ],
    );

    return HomeCard(
      padding: EdgeInsets.zero,
      borderColor: quick ? AppColors.cDC2626.withValues(alpha: 0.45) : null,
      borderWidth: quick ? 1.5 : 1,
      onTap: () => context.push(AppRoutes.quickRequestPath(order.number)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (quick)
            _QuickBanner(
              seconds: order.secondsLeft ?? AppConstants.quickOrderSeconds,
              color: red,
              onFinished: () => OrderActions.expire(context, order),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: c.primaryLight,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      s.statusNewRequest,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 11,
                        height: 13 / 11,
                        fontWeight: FontWeight.w600,
                        color: c.primary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    s.timeAgo(order.createdAt),
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: c.hint,
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: body,
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final String icon;
  final String text;
  final TextStyle style;

  const _Meta({required this.icon, required this.text, required this.style});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSvgIcon(icon, size: 15, color: context.color.textSecondary),
        const SizedBox(width: 5),
        Flexible(
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
        ),
      ],
    );
  }
}

/// "⚡ TEZKOR BUYURTMA · 1 daqiqa ichida javob bering · (47)".
class _QuickBanner extends StatelessWidget {
  final int seconds;
  final Color color;
  final VoidCallback onFinished;

  const _QuickBanner({required this.seconds, required this.color, required this.onFinished});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      color: color.withValues(alpha: 0.08),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: AppSvgIcon(context.appSvgs.zap, size: 18, color: AppColors.cFFFFFF),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.quickOrderUpper,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    height: 15 / 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.72,
                    color: color,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  s.answerInOneMinute,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    height: 15 / 12,
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          CountdownRing(
            seconds: seconds,
            size: 48,
            strokeWidth: 3.5,
            fontSize: 14,
            color: color,
            onFinished: onFinished,
          ),
        ],
      ),
    );
  }
}
