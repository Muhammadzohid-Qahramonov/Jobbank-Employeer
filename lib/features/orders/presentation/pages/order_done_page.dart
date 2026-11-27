import '../../../../src.dart';

/// "Buyurtma bajarildi!" (dizayn E3.7).
class OrderDonePage extends StatelessWidget {
  final String number;

  const OrderDonePage({super.key, required this.number});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final order = context.select<OrdersBloc, OrderEntity?>((b) => b.state.byNumber(number));
    if (order == null) return const NotFoundPage();
    final start = order.startedAt ?? order.createdAt;
    final end = order.finishedAt ?? DateTime.now();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 56),
                  child: Column(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.success.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Container(
                          width: 84,
                          height: 84,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.c16A34A,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.c16A34A.withValues(alpha: 0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: AppSvgIcon(context.appSvgs.check, size: 40, color: AppColors.cFFFFFF),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        s.orderDoneTitle,
                        textAlign: TextAlign.center,
                        style: context.appTextTheme.displaySmall,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s.orderDoneText,
                        textAlign: TextAlign.center,
                        style: context.appTextTheme.bodyMedium.copyWith(color: c.textSecondary),
                      ),
                      const SizedBox(height: 24),
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    s.yourEarning,
                                    style: context.appTextTheme.caption.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Text(
                                  order.number,
                                  style: context.appTextTheme.caption.copyWith(color: c.hint),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '+${s.money(order.total)}',
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: c.success,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Divider(color: c.border, height: 1),
                            const SizedBox(height: 12),
                            IconTextRow(
                              icon: context.appSvgs.timeCircle,
                              text: s.workTimeLine(s.durationText(end.difference(start))),
                              style: context.appTextTheme.caption.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            IconTextRow(
                              icon: context.appSvgs.calendar,
                              text: '${s.relativeDay(start)}, ${s.hm(start)} — ${s.hm(end)}',
                              style: context.appTextTheme.caption.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AppButton(
                label: s.backToHome,
                icon: context.appSvgs.home,
                expand: true,
                height: 52,
                onPressed: () => context.go(AppRoutes.home),
              ),
              const SizedBox(height: 12),
              AppButton.tonal(
                label: s.orderDetails,
                expand: true,
                height: 52,
                onPressed: () => context.pushReplacement(AppRoutes.orderDetailPath(number)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
