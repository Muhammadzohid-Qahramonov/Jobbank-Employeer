import 'dart:async';

import '../../../../src.dart';

/// Pastki navigatsiyali asosiy oyna. Har bir tab o'z navigatsiya stekini
/// saqlaydi (go_router StatefulShellRoute).
///
/// API'da real-vaqt (WebSocket/Pusher) hali ulanmagan, shuning uchun:
/// * onlayn paytda buyurtmalar (`provider/orders` + `tezkor/orders/available`)
///   har [_ordersEvery] da;
/// * bildirishnomalar har [_notificationsEvery] da;
/// * ilova fonga o'tganda so'rovlar to'xtaydi, qaytganda bir marta yangilanadi.
/// Barcha fon so'rovlari "silent" — ekranda skelet/miltillash bo'lmaydi.
class MainShellPage extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainShellPage({super.key, required this.navigationShell});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> with WidgetsBindingObserver {
  static const Duration _tick = Duration(seconds: 20);
  static const Duration _ordersEvery = Duration(seconds: 20);
  static const Duration _notificationsEvery = Duration(seconds: 60);

  /// Onlayn paytda joylashuv har 5 daqiqada yuboriladi (`POST /provider/location`).
  static const Duration _locationEvery = Duration(minutes: 5);

  Timer? _timer;
  DateTime? _lastOrdersAt;
  DateTime? _lastNotificationsAt;
  DateTime? _lastLocationAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Kirish / ro'yxatdan o'tishdan keyin barcha ma'lumotlar bir marta yuklanadi.
    if (!StaticMode.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final now = DateTime.now();
        _lastOrdersAt = now;
        _lastNotificationsAt = now;
        context.read<ProfileBloc>().add(const ProfileStarted());
        context.read<HomeBloc>().add(const HomeStarted());
        context.read<OrdersBloc>().add(const OrdersLoaded());
        context.read<WorkSettingsBloc>().add(const WorkSettingsStarted());
        context.read<MyServicesBloc>().add(const MyServicesStarted());
        context.read<NotificationsBloc>().add(const NotificationsStarted());
      });
    }
    _startPolling();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _poll(force: true);
      _startPolling();
    } else if (state == AppLifecycleState.paused) {
      _timer?.cancel();
    }
  }

  void _startPolling() {
    _timer?.cancel();
    if (StaticMode.enabled) return;
    _timer = Timer.periodic(_tick, (_) => _poll());
  }

  static bool _due(DateTime? last, Duration every) =>
      last == null || DateTime.now().difference(last) >= every;

  void _poll({bool force = false}) {
    if (!mounted || StaticMode.enabled) return;
    final online = context.read<HomeBloc>().state.online;
    final now = DateTime.now();
    if (force) {
      // Fondan qaytganda: holat (onlayn/oflayn, bugungi ko'rsatkichlar) ham.
      context.read<HomeBloc>().add(const HomeStarted(silent: true));
    }
    // Oflayn ustaga yangi buyurtma kelmaydi — faqat fondan qaytganda tekshiramiz.
    if ((online && _due(_lastOrdersAt, _ordersEvery)) || force) {
      _lastOrdersAt = now;
      context.read<OrdersBloc>().add(const OrdersRefreshed(silent: true));
    }
    if (force || _due(_lastNotificationsAt, _notificationsEvery)) {
      _lastNotificationsAt = now;
      context.read<NotificationsBloc>().add(const NotificationsStarted(silent: true));
      // O'qilmagan xabarlar va faol buyurtma (`provider/dashboard`).
      if (!force) context.read<HomeBloc>().add(const HomeStarted(silent: true));
    }
    _reportLocation(online);
  }

  void _reportLocation(bool online) {
    final last = _lastLocationAt;
    if (!online || (last != null && DateTime.now().difference(last) < _locationEvery)) return;
    _lastLocationAt = DateTime.now();
    sl<HomeRepository>().reportLocation().ignore();
  }

  void _onTap(int index) {
    widget.navigationShell.goBranch(
      index,
      // Joriy tabni qayta bossa — tabning boshiga qaytadi.
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Kontent suzuvchi pastki menyu ortidan ham ko'rinadi.
      extendBody: true,
      body: widget.navigationShell,
      bottomNavigationBar: UstaBottomNav(
        currentIndex: widget.navigationShell.currentIndex,
        onTap: _onTap,
      ),
    );
  }
}
