import '../../src.dart';

/// Segmentli tablar (dizayn: `AppTabBar` — kulrang fon, tanlangani oq karta,
/// ko'k qalin yozuv). 44px balandlik.
///
/// [controller] berilsa (yoki atrofda `DefaultTabController` bo'lsa) — Material
/// [TabBar] sifatida ishlaydi. Aks holda [selected] / [onChanged] bilan.
class AppTabBar extends StatelessWidget implements PreferredSizeWidget {
  final List<String> labels;
  final TabController? controller;
  final int selected;
  final ValueChanged<int>? onChanged;

  /// `true` — TabController (yoki DefaultTabController) bilan ishlaydi.
  final bool useController;

  const AppTabBar({
    super.key,
    required this.labels,
    this.controller,
    this.useController = true,
  })  : selected = 0,
        onChanged = null;

  const AppTabBar.manual({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  })  : controller = null,
        useController = false;

  @override
  Size get preferredSize => const Size.fromHeight(44);

  static TextStyle _style(BuildContext context, bool active) => TextStyle(
        fontFamily: AppTextStyles.fontFamily,
        fontSize: 13,
        height: 16 / 13,
        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
        color: active ? context.color.primary : context.color.textSecondary,
      );

  BoxDecoration _indicator(BuildContext context) => BoxDecoration(
        color: context.color.surface,
        borderRadius: BorderRadius.circular(9),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F1729).withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final Widget child;
    if (useController) {
      child = TabBar(
        controller: controller,
        indicator: _indicator(context),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelPadding: EdgeInsets.zero,
        splashBorderRadius: BorderRadius.circular(9),
        overlayColor: WidgetStatePropertyAll(c.primary.withValues(alpha: 0.06)),
        onTap: (_) => PressEffect.selection(),
        labelStyle: _style(context, true),
        unselectedLabelStyle: _style(context, false),
        labelColor: c.primary,
        unselectedLabelColor: c.textSecondary,
        tabs: [
          for (final label in labels)
            Tab(
              height: 36,
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
        ],
      );
    } else {
      child = Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (i != selected) PressEffect.selection();
                  onChanged?.call(i);
                },
                // Bosilganda tanlanmagan tab och ko'k fonga o'tadi.
                child: PressEffect.builder(
                  scale: 0.96,
                  builder: (context, pressed) => AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: i == selected
                        ? _indicator(context)
                        : BoxDecoration(
                            color: pressed ? PressEffect.pressedColor(context) : Colors.transparent,
                            borderRadius: BorderRadius.circular(9),
                          ),
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: pressed && i != selected
                          ? _style(context, false).copyWith(color: context.color.primary)
                          : _style(context, i == selected),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    }
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}
