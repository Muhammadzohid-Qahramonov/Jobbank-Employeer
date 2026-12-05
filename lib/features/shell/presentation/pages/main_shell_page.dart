import '../../../../src.dart';

/// Pastki navigatsiyali asosiy oyna. Har bir tab o'z navigatsiya stekini
/// saqlaydi (go_router StatefulShellRoute).
///
/// Barcha ma'lumot va real vaqt obunalari bloclarda; bu sahifa faqat ilova
/// holatiga qarab ularga event yuboradi:
/// * kirishda — hammasi bir marta yuklanadi, push token backendga yuboriladi
///   ([PushStarted]), va real vaqt tinglash boshlanadi
///   ([OrdersWatchStarted], [NotificationsWatchStarted], [ChatUnreadWatchStarted],
///   [HomeLocationTrackingStarted]);
/// * fonga o'tganda — tinglash to'xtaydi; qaytganda — hammasi jim qayta olinadi;
/// * buyurtma hodisasi kelganda ([OrdersState.liveVersion]) — bosh sahifa ham.
class MainShellPage extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainShellPage({super.key, required this.navigationShell});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> with WidgetsBindingObserver {
  // `dispose` da context ishlatib bo'lmaydi — bloclar oldindan olinadi.
  late final HomeBloc _home;
  late final OrdersBloc _orders;
  late final NotificationsBloc _notifications;
  late final ChatUnreadBloc _chatUnread;

  @override
  void initState() {
    super.initState();
    _home = context.read<HomeBloc>();
    _orders = context.read<OrdersBloc>();
    _notifications = context.read<NotificationsBloc>();
    _chatUnread = context.read<ChatUnreadBloc>();
    WidgetsBinding.instance.addObserver(this);
    // Kirish / ro'yxatdan o'tishdan keyin barcha ma'lumotlar bir marta yuklanadi.
    // Kirish paytidagi birinchi yuklanish (o'qilmaganlar 0 → N) vibratsiya bermasin.
    AppHaptics.quietFor(const Duration(seconds: 5));
    if (!StaticMode.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<ProfileBloc>().add(const ProfileStarted());
        _home.add(const HomeStarted());
        _orders.add(const OrdersLoaded());
        context.read<WorkSettingsBloc>().add(const WorkSettingsStarted());
        context.read<MyServicesBloc>().add(const MyServicesStarted());
        _notifications.add(const NotificationsStarted());
        _chatUnread.add(const ChatUnreadRefreshed());
        // Push: ruxsat + FCM token backendga (`POST /auth/device-token`).
        context.read<PushBloc>().add(const PushStarted());
        _watch();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _unwatch();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (StaticMode.enabled) return;
    if (state == AppLifecycleState.resumed) {
      // Fondagi xabarlar tizim bildirishnomasi bilan kelgan — qayta yuklanishda
      // vibratsiya bo'lmaydi.
      AppHaptics.quietFor(const Duration(seconds: 4));
      // Fonda bo'lgan paytdagi hodisalar kelmagan — hammasi bir marta qayta olinadi.
      _home.add(const HomeStarted(silent: true));
      _orders.add(const OrdersRefreshed(silent: true));
      _notifications.add(const NotificationsStarted(silent: true));
      _chatUnread.add(const ChatUnreadRefreshed());
      _watch();
    } else if (state == AppLifecycleState.paused) {
      _unwatch();
    }
  }

  void _watch() {
    if (StaticMode.enabled) return;
    _orders.add(const OrdersWatchStarted());
    _notifications.add(const NotificationsWatchStarted());
    _chatUnread.add(const ChatUnreadWatchStarted());
    _home.add(const HomeLocationTrackingStarted());
  }

  void _unwatch() {
    _orders.add(const OrdersWatchStopped());
    _notifications.add(const NotificationsWatchStopped());
    _chatUnread.add(const ChatUnreadWatchStopped());
    _home.add(const HomeLocationTrackingStopped());
  }

  /// Pastki menyu: 0 Bosh · 1 Buyurtmalar · 2 "+" Yangi xizmat · 3 Daromad ·
  /// 4 Profil. "+" shell tabi emas — alohida sahifa sifatida ochiladi,
  /// shuning uchun menyu indekslari shell branch indekslariga moslanadi.
  static const int _quick = UstaBottomNav.quick;

  static int _branchOf(int navIndex) => navIndex < _quick ? navIndex : navIndex - 1;

  static int _navOf(int branchIndex) => branchIndex < _quick ? branchIndex : branchIndex + 1;

  void _onTap(int index) {
    if (index == _quick) {
      context.push(AppRoutes.serviceForm);
      return;
    }
    final branch = _branchOf(index);
    // "Buyurtmalar" ochildi — AppBar'dagi chat belgisi serverdagi son bilan
    // tenglashadi (hodisasiz o'zgarishlar, masalan boshqa qurilmada o'qilgani).
    if (index == 1 && !StaticMode.enabled) _chatUnread.add(const ChatUnreadRefreshed());
    widget.navigationShell.goBranch(
      branch,
      // Joriy tabni qayta bossa — tabning boshiga qaytadi.
      initialLocation: branch == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Buyurtma hodisasi (real vaqt) — bosh sahifa (faol buyurtma, ko'rsatkichlar) ham.
    return BlocListener<OrdersBloc, OrdersState>(
      listenWhen: (a, b) => a.liveVersion != b.liveVersion,
      listener: (context, _) => _home.add(const HomeStarted(silent: true)),
      child: PushListener(
        child: Scaffold(
          // Kontent suzuvchi pastki menyu ortidan ham ko'rinadi.
          extendBody: true,
          body: widget.navigationShell,
          bottomNavigationBar: UstaBottomNav(
            currentIndex: _navOf(widget.navigationShell.currentIndex),
            onTap: _onTap,
          ),
        ),
      ),
    );
  }
}
