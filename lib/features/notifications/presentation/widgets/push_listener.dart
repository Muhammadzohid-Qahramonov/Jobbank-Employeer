import '../../../../src.dart';

/// [PushBloc] natijalarini bajaradi (UI ta'sirlari):
/// * ilova ochiq paytdagi push — bildirishnoma 🔔 ro'yxatiga qo'shiladi,
///   tegishli bloclar yangilanadi va ekran tepasida [PushBanner] chiqadi
///   (ochiq chatning xabari ko'rsatilmaydi). Banner bosilsa — push
///   bosilgandek ([PushTapped]);
/// * bosilgan push — bildirishnoma o'qilgan bo'ladi va sahifa ochiladi.
class PushListener extends StatelessWidget {
  final Widget child;

  const PushListener({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<PushBloc, PushState>(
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
