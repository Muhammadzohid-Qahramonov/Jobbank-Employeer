import '../../src.dart';

/// Pastga tortib yangilash (pull-to-refresh) — ilova ranglarida.
///
/// [child] scroll bo'lishi shart; qisqa ro'yxatlarda ham ishlashi uchun
/// `AlwaysScrollableScrollPhysics` qo'ying. Scroll bo'lmaydigan holatlar
/// (bo'sh/xato oynasi) uchun — [AppRefresh.fill].
class AppRefresh extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;

  const AppRefresh({super.key, required this.onRefresh, required this.child});

  /// Ekranni to'ldiruvchi scroll bo'lmaydigan [child] (masalan, `ErrorView`).
  static Widget fill({required Future<void> Function() onRefresh, required Widget child}) {
    return AppRefresh(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [SizedBox(height: constraints.maxHeight, child: child)],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return RefreshIndicator(
      onRefresh: onRefresh,
      // Shisha AppBar ostida (`extendBodyBehindAppBar`) — indikator panel
      // ostidan chiqadi.
      edgeOffset: MediaQuery.paddingOf(context).top,
      color: c.primary,
      backgroundColor: c.surface,
      child: child,
    );
  }
}
