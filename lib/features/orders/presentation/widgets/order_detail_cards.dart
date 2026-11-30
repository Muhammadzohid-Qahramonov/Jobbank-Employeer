import '../../../../src.dart';

/// Karta ichidagi kichik sarlavha ("Mijoz", "Manzil", "Xizmat").
class CardLabel extends StatelessWidget {
  final String text;

  const CardLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: AppTextStyles.fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: context.color.textSecondary,
      ),
    );
  }
}

/// "Buyurtma holati" kartasi: holat yorlig'i va 3 bosqichli stepper.
class OrderStatusCard extends StatelessWidget {
  final OrderEntity order;

  const OrderStatusCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(s.orderStatus, style: context.appTextTheme.titleSmall),
              ),
              OrderStatusPill(status: order.status),
            ],
          ),
          const SizedBox(height: 16),
          OrderStepper(step: order.status.step),
        ],
      ),
    );
  }
}

/// 3 bosqich: Biriktirildi — Ish boshlandi — Bajarildi.
class OrderStepper extends StatelessWidget {
  /// Joriy bosqich (0..2). Undan oldingilari bajarilgan (✓).
  final int step;

  const OrderStepper({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final labels = [s.statusAssigned, s.statusStarted, s.statusCompleted];

    Widget circle(int i) {
      final done = i < step || (step == 2 && i == 2);
      final current = i == step && step != 2;
      return Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? c.success : (current ? c.primary : c.surfaceSecondary),
          border: done || current ? null : Border.all(color: c.border),
        ),
        child: done
            ? AppSvgIcon(context.appSvgs.check, size: 14, color: AppColors.cFFFFFF)
            : Text(
                '${i + 1}',
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: current ? AppColors.cFFFFFF : c.textSecondary,
                ),
              ),
      );
    }

    return Stack(
      children: [
        // Bosqichlar orasidagi chiziqlar (doiralar markazidan markazigacha).
        Positioned(
          top: 13,
          left: 0,
          right: 0,
          child: Row(
            children: [
              const Spacer(),
              Expanded(flex: 2, child: Container(height: 2, color: step >= 1 ? c.success : c.border)),
              Expanded(flex: 2, child: Container(height: 2, color: step >= 2 ? c.success : c.border)),
              const Spacer(),
            ],
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 3; i++)
              Expanded(
                child: Column(
                  children: [
                    circle(i),
                    const SizedBox(height: 8),
                    Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 12,
                        fontWeight: i == step && step != 2 ? FontWeight.w700 : FontWeight.w500,
                        color: i == step && step != 2
                            ? c.primary
                            : (i < step || step == 2 ? c.textPrimary : c.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// "Mijoz" kartasi: ism, yashirin raqam, chat va qo'ng'iroq tugmalari.
class OrderClientCard extends StatelessWidget {
  final OrderEntity order;

  const OrderClientCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardLabel(s.client),
          const SizedBox(height: 10),
          Row(
            children: [
              InitialsAvatar(name: order.clientName, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.clientName, style: context.appTextTheme.titleMedium.copyWith(fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(
                      PhoneUtils.display(order.clientPhone),
                      style: context.appTextTheme.caption.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              CircleIconButton(
                icon: context.appSvgs.chat,
                color: c.primary,
                size: 42,
                onTap: () => context.push(AppRoutes.orderChatPath(order.number)),
              ),
              const SizedBox(width: 10),
              CircleIconButton(
                icon: context.appSvgs.calling,
                color: c.success,
                size: 42,
                onTap: () => OrderActions.callClient(context, order),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Manzil" kartasi: xarita, to'liq manzil va "Yo'nalishni ochish".
class OrderAddressCard extends StatelessWidget {
  final OrderEntity order;

  const OrderAddressCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardLabel(s.address),
          const SizedBox(height: 10),
          if (order.location != null)
            OrderRouteMap(
              destination: order.location!,
              height: 150,
              onTap: () => OrderActions.openRoute(context, order),
            )
          else
            const MapPreview(height: 130, pinSize: 36),
          const SizedBox(height: 12),
          IconTextRow(icon: context.appSvgs.location, text: order.fullAddress),
          const SizedBox(height: 12),
          AppButton.tonal(
            label: s.openRoute,
            icon: context.appSvgs.map,
            height: 44,
            expand: true,
            onPressed: () => OrderActions.openRoute(context, order),
          ),
        ],
      ),
    );
  }
}

/// "Xizmat" kartasi: xizmat qatori, mijoz izohi va buyurtma vaqti.
class OrderServiceCard extends StatelessWidget {
  final OrderEntity order;

  /// `true` — izoh va vaqt o'rniga faqat manzil qatori (E3.4).
  final bool withAddress;

  const OrderServiceCard({super.key, required this.order, this.withAddress = false});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardLabel(s.service),
          const SizedBox(height: 10),
          OrderServiceRow(
            kind: order.kind,
            title: order.serviceTitle,
            subtitle: order.categoryWithQuantity(context),
            price: s.money(order.total),
          ),
          if (withAddress) ...[
            const SizedBox(height: 12),
            IconTextRow(icon: context.appSvgs.location, text: order.fullAddress),
          ] else ...[
            if (order.comment.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.surfaceSecondary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AppSvgIcon(context.appSvgs.message, size: 16, color: c.textSecondary),
                        const SizedBox(width: 6),
                        CardLabel(s.clientComment),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      order.comment,
                      style: context.appTextTheme.bodyMedium.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Divider(color: c.border, height: 1),
            const SizedBox(height: 12),
            KeyValueRow(label: s.orderTimeLabel, value: s.dayTime(order.createdAt), fontSize: 13),
          ],
        ],
      ),
    );
  }
}
