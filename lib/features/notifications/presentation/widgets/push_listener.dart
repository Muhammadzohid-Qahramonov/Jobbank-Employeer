import '../../../../src.dart';

/// [PushBloc] natijalarini bajaradi (UI ta'sirlari):
/// * ilova ochiq paytdagi push — bildirishnoma 🔔 ro'yxatiga qo'shiladi,
///   tegishli bloclar yangilanadi va ekran tepasida [PushBanner] chiqadi
///   (ochiq chatning xabari ko'rsatilmaydi). Banner bosilsa — push
///   bosilgandek ([PushTapped]);
/// * bosilgan push — bildirishnoma o'qilgan bo'ladi va sahifa ochiladi;
/// * yangi bildirishnoma (push yoki real vaqt) yoki chatda yangi xabar —
///   kichik vibratsiya ([AppHaptics.newMessage]; takrorlar birlashadi).
class PushListener extends StatelessWidget {
  final Widget child;

  const PushListener({super.key, required this.child});

  /// Xabari ko'rsatilgan buyurtmalar (raqam → qachon): push va real vaqt
  /// (`order.offered`) ikkalasi kelsa — bitta xabar.
  static final Map<String, DateTime> _announced = {};

  static bool _announce(String number) {
    final now = DateTime.now();
    _announced.removeWhere((_, at) => now.difference(at) > const Duration(minutes: 5));
    if (_announced.containsKey(number)) return false;
    _announced[number] = now;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<PushBloc, PushState>(
          listenWhen: (a, b) => b.effect != null && !identical(a.effect, b.effect),
          listener: (context, state) {
            switch (state.effect) {
              case final PushArrived effect:
                _arrived(context, effect);
              case final PushOpened effect:
                _opened(context, effect);
              case null:
                break;
            }
          },
        ),
        // Yangi tezkor taklif (Pusher `order.offered` yoki ro'yxat yangilanishi):
        // push kelmagan bo'lsa ham vibratsiya va ekran tepasida xabar.
        BlocListener<OrdersBloc, OrdersState>(
          listenWhen: (a, b) => b.offeredSeq != a.offeredSeq,
          listener: _offered,
        ),
        // Real vaqtda yangi bildirishnoma (Pusher `notification.created`).
        BlocListener<NotificationsBloc, NotificationsState>(
          listenWhen: (a, b) => b.arrived > a.arrived,
          listener: (_, _) => AppHaptics.newMessage(),
        ),
        // Chatlarda o'qilmagan xabar ko'paydi (ochiq bo'lmagan chatga yangi xabar).
        BlocListener<ChatUnreadBloc, ChatUnreadState>(
          listenWhen: (a, b) => b.total > a.total,
          listener: (_, _) => AppHaptics.newMessage(),
        ),
      ],
      child: child,
    );
  }

  void _refreshOrders(BuildContext context) {
    context.read<OrdersBloc>().add(const OrdersRefreshed(silent: true));
    context.read<HomeBloc>().add(const HomeStarted(silent: true));
  }

  void _arrived(BuildContext context, PushArrived effect) {
    final notification = effect.notification;
    context.read<NotificationsBloc>().add(
          notification != null
              // Push'dan yasalgan nusxa — ro'yxatda bo'lsa almashtirilmaydi.
              ? NotificationReceived(notification, replace: false)
              : const NotificationsStarted(silent: true),
        );
    if (effect.refreshOrders) _refreshOrders(context);
    if (effect.refreshChats) context.read<ChatUnreadBloc>().add(const ChatUnreadRefreshed());

    // Ko'rinadigan push (jim push emas) — kichik vibratsiya.
    if (effect.title.isNotEmpty || effect.body.isNotEmpty) AppHaptics.newMessage();
    // Yangi ariza haqida push — real vaqt orqali kelganda qayta xabar berilmaydi.
    final pushedOrder = NotificationLinks.orderNumberOf(effect.data);
    if (pushedOrder != null && const {'quick_order', 'tezkor_order', 'new_order'}.contains(effect.type)) {
      _announce(pushedOrder);
    }

    // Shu chat ochiq — xabar ekranda ko'rinib turibdi.
    final chat = effect.chatNumber;
    if (chat != null && chat == context.read<ChatUnreadBloc>().state.open) return;
    // Jim push (masalan `order_taken`) — faqat ma'lumot yangilanadi.
    if (effect.title.isEmpty && effect.body.isEmpty) return;
    // Banner navigator ichidagi kontekstdan (mavzu, til) chiziladi.
    final bannerContext = rootNavigatorKey.currentContext;
    if (bannerContext == null) return;
    final s = bannerContext.s;
    final type = notificationTypeFromApi(effect.type);
    final push = context.read<PushBloc>();
    PushBanner.show(
      bannerContext,
      title: effect.title.isNotEmpty ? effect.title : (effect.isChat ? s.newMessage : s.notificationTitle(type)),
      body: effect.body,
      type: type,
      isChat: effect.isChat,
      imageUrl: effect.imageUrl,
      initials: effect.isChat ? _initials(effect.title) : null,
      onTap: () => push.add(PushTapped(effect.data)),
    );
  }

  /// Yangi tezkor taklif(lar): bittasi haqida xabar (eng birinchisi).
  void _offered(BuildContext context, OrdersState state) {
    for (final number in state.offered) {
      final order = state.byNumber(number);
      if (order == null || order.status != OrderStatus.newRequest) continue;
      if (!_announce(number)) continue;
      AppHaptics.newMessage();
      final router = GoRouter.of(context);
      final path = AppRoutes.quickRequestPath(number);
      // Shu ariza sahifasi ochiq — xabar shart emas.
      if (router.routerDelegate.currentConfiguration.uri.path == path) return;
      final bannerContext = rootNavigatorKey.currentContext;
      if (bannerContext == null) return;
      PushBanner.show(
        bannerContext,
        title: bannerContext.s.newQuickOrder,
        body: [order.serviceTitle, order.address].where((p) => p.trim().isNotEmpty).join(' · '),
        type: NotificationType.quickOrder,
        onTap: () => router.push(path),
      );
      return;
    }
  }

  /// "Dilnoza Rahimova" → "DR".
  static String _initials(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((e) => e.isNotEmpty)
      .take(2)
      .map((e) => e[0].toUpperCase())
      .join();

  void _opened(BuildContext context, PushOpened effect) {
    final id = effect.notificationId;
    context.read<NotificationsBloc>().add(
          // Ro'yxatda bo'lmasa bloc o'zi serverdan qayta oladi.
          id != null ? NotificationRead(id) : const NotificationsStarted(silent: true),
        );
    if (effect.refreshOrders) _refreshOrders(context);
    if (effect.refreshChats) context.read<ChatUnreadBloc>().add(const ChatUnreadRefreshed());
    final router = GoRouter.of(context);
    if (effect.replace) {
      router.go(effect.location);
    } else {
      router.push(effect.location);
    }
  }
}
