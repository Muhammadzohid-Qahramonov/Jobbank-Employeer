import '../../../../src.dart';

/// Yangi so'rov tafsiloti (dizayn E2.3 — "Tezkor buyurtma so'rovi"):
/// tepada xarita, pastda so'rov ma'lumotlari va "Rad etish / Qabul qilish".
class RequestPage extends StatelessWidget {
  final String number;

  const RequestPage({super.key, required this.number});

  static const double _mapHeight = 300;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    // Faqat shu buyurtma va uning "band" holati: boshqa buyurtmalar
    // o'zgarganda sahifa (va ustidagi xarita) qayta qurilmaydi.
    final (order, busy, status) = context.select<OrdersBloc, (OrderEntity?, bool, RequestStatus)>(
      (b) => (b.state.byNumber(number), b.state.isBusy(number), b.state.status),
    );
    // Allaqachon qabul qilingan / boshlangan / tugagan (masalan eski
    // bildirishnomadan ochildi) — "Qabul qilish" emas, buyurtma tafsiloti.
    final gone = order != null && order.isQuick && order.status == OrderStatus.cancelled;
    if (order != null && order.status != OrderStatus.newRequest && !gone) {
      return OrderDetailPage(number: number);
    }
    if (order == null || gone) {
      // Push'dan ochildi, ro'yxat hali yuklanmagan — kutamiz.
      if (order == null && (status == RequestStatus.initial || status == RequestStatus.loading)) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: UstaAppBar(title: Text(number)),
          body: const BelowAppBar(child: Center(child: CircularProgressIndicator())),
        );
      }
      // Ariza yo'q: muddati o'tgan yoki boshqa usta olgan (`order.taken`).
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: UstaAppBar(title: Text(number)),
        body: BelowAppBar(
          child: EmptyView(
            icon: context.appSvgs.timeCircle,
            title: s.offerGoneTitle,
            subtitle: s.offerGoneText,
          ),
        ),
      );
    }
    final quick = order.isQuick;
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _mapHeight + topInset,
            child: _RequestMap(order: order, topInset: topInset),
          ),
          Positioned(
            top: topInset + 12,
            left: 16,
            // Ilovadagi boshqa "orqaga" tugmalari bilan bir xil shisha doira.
            child: AppBackButton(icon: context.appSvgs.closeSmall, onTap: () => context.pop()),
          ),
          Positioned.fill(
            top: _mapHeight + topInset - 24,
            child: Container(
              decoration: BoxDecoration(
                color: c.background,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                children: [
                  if (quick)
                    _QuickHeader(
                      seconds: order.remainingSeconds ?? AppConstants.quickOrderSeconds,
                      onFinished: () async {
                        final shown = await OrderActions.expire(context, order);
                        if (shown && context.mounted && context.canPop()) context.pop();
                      },
                    )
                  else
                    Align(
                      alignment: Alignment.centerLeft,
                      child: StatusPill(label: s.statusNewRequest, color: c.primary),
                    ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.surfaceSecondary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: OrderServiceRow(
                      kind: order.kind,
                      title: order.titleWithQuantity(s),
                      subtitle: order.kind.categoryOf(context.lang),
                      price: s.money(order.price),
                      priceColor: quick ? c.danger : c.primary,
                      iconSize: 56,
                      titleSize: 16,
                    ),
                  ),
                  const SizedBox(height: 14),
                  IconTextRow(icon: context.appSvgs.location, text: order.fullAddress),
                  if (order.comment.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    IconTextRow(
                      icon: context.appSvgs.message,
                      text: '«${order.comment}»',
                      style: context.appTextTheme.bodyMedium.copyWith(color: c.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: order.status != OrderStatus.newRequest
          ? null
          : BottomActionBar(
              child: Row(
                children: [
                  Expanded(
                    child: AppButton.outline(
                      label: s.reject,
                      icon: context.appSvgs.closeSmall,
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
                      variant: quick ? AppButtonVariant.dangerSolid : AppButtonVariant.primary,
                      onPressed: () => OrderActions.accept(context, order, replace: true),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _QuickHeader extends StatelessWidget {
  final int seconds;
  final VoidCallback onFinished;

  const _QuickHeader({required this.seconds, required this.onFinished});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
      decoration: BoxDecoration(
        color: c.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.danger.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          CountdownRing(
            seconds: seconds,
            size: 84,
            strokeWidth: 6,
            fontSize: 25,
            onFinished: onFinished,
          ),
          const SizedBox(height: 12),
          Text(
            s.quickOrderTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: c.danger,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.quickOrderText,
            textAlign: TextAlign.center,
            style: context.appTextTheme.caption.copyWith(
              fontSize: 13,
              height: 18 / 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tepadagi xarita: Yandex xaritasi (marshrut bilan) va "🗺 2.4 km · 8 daq"
/// yorlig'i. Yandex marshrutni hisoblagach yorliq aniq qiymatlar bilan yangilanadi.
class _RequestMap extends StatefulWidget {
  final OrderEntity order;
  final double topInset;

  const _RequestMap({required this.order, required this.topInset});

  @override
  State<_RequestMap> createState() => _RequestMapState();
}

class _RequestMapState extends State<_RequestMap> {
  RouteInfo? _route;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final order = widget.order;
    final location = order.location;

    final String? label = _route != null
        ? '${_route!.distance} · ${_route!.duration}'
        : (order.distanceKm == null
            ? null
            : [
                s.km(order.distanceKm!),
                if (order.etaMinutes != null) s.minutesShort(order.etaMinutes!),
              ].join(' · '));

    return Stack(
      children: [
        Positioned.fill(
          child: location == null
              ? const MapPreview(height: double.infinity, radius: 0)
              : OrderRouteMap(
                  destination: location,
                  height: double.infinity,
                  radius: 0,
                  interactive: true,
                  onRoute: (info) {
                    if (mounted) setState(() => _route = info);
                  },
                ),
        ),
        if (label != null)
          Positioned(
            top: widget.topInset + 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.c000000.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppSvgIcon(context.appSvgs.map, size: 16, color: c.primary),
                  const SizedBox(width: 6),
                  Text(label, style: context.appTextTheme.labelLarge.copyWith(fontSize: 13)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
