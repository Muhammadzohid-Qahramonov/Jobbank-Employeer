import 'dart:async';

import '../../../../src.dart';

/// Pastki navigatsiyali asosiy oyna. Har bir tab o'z navigatsiya stekini
/// saqlaydi (go_router StatefulShellRoute).
///
/// API'da real-vaqt (WebSocket) hali ulanmagan — yangi so'rovlar va
/// bildirishnomalar har [_pollEvery] da qayta so'raladi.
class MainShellPage extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainShellPage({super.key, required this.navigationShell});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> with WidgetsBindingObserver {
  static const Duration _pollEvery = Duration(seconds: 20);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Ilova ochilganda bloclar token bo'lmagan holatda yuklangan bo'lishi
    // mumkin (kirish / ro'yxatdan o'tishdan oldin) — hammasini qayta yuklaymiz.
    if (!StaticMode.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<ProfileBloc>().add(const ProfileStarted());
        context.read<HomeBloc>().add(const HomeStarted());
        context.read<OrdersBloc>().add(const OrdersLoaded());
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
      _refresh();
      _startPolling();
    } else if (state == AppLifecycleState.paused) {
      _timer?.cancel();
    }
  }

  void _startPolling() {
    _timer?.cancel();
    if (StaticMode.enabled) return;
    _timer = Timer.periodic(_pollEvery, (_) => _refresh());
  }

  void _refresh() {
    if (!mounted || StaticMode.enabled) return;
    context.read<OrdersBloc>().add(const OrdersRefreshed());
    context.read<NotificationsBloc>().add(const NotificationsStarted());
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
