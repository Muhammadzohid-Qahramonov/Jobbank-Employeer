import '../../../../src.dart';

/// Pastki menyu (dizayn: `Usta/BottomNav`) — suzib turuvchi yumaloq panel:
/// Bosh sahifa · Buyurtmalar · [+ Yangi] · Daromad · Profil.
///
/// Markazdagi gradient tugma (`Create FAB`, 56px, oq 4px hoshiya) yangi
/// xizmat qo'shish oynasini ochadi (dizayn E4.2).
///
/// `Scaffold(extendBody: true)` bilan ishlatiladi — kontent panel ortidan
/// ko'rinib turadi.
class UstaBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const UstaBottomNav({super.key, required this.currentIndex, required this.onTap});

  static const double _barHeight = 64;

  /// FAB panel tepasidan shuncha chiqib turadi.
  static const double _fabLift = 18;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final isDark = context.isDarkMode;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // Dizaynda panel ostida 18px (home indicator joyi) qoladi.
    final bottomGap = safeBottom > 0 ? (safeBottom - 16).clamp(10.0, 40.0) : 12.0;
    final newRequests = context.select<OrdersBloc, int>((b) => b.state.newRequests.length);

    final bar = Container(
      height: _barHeight,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F1729).withValues(alpha: isDark ? 0.32 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: const Color(0xFF0F1729).withValues(alpha: isDark ? 0.20 : 0.04),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          _NavItem(
            icon: context.appSvgs.home,
            activeIcon: context.appSvgs.homeBold,
            label: s.home,
            selected: currentIndex == 0,
            onTap: () => onTap(0),
          ),
          _NavItem(
            icon: context.appSvgs.document,
            activeIcon: context.appSvgs.document,
            label: s.orders,
            badge: newRequests,
            selected: currentIndex == 1,
            onTap: () => onTap(1),
          ),
          // FAB ostidagi joy va "Yangi" yozuvi.
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                PressEffect.light();
                context.push(AppRoutes.serviceForm);
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 28),
                  const SizedBox(height: 3),
                  Text(
                    s.newShort,
                    maxLines: 1,
                    style: context.appTextTheme.navLabel.copyWith(
                      color: c.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _NavItem(
            icon: context.appSvgs.graph,
            activeIcon: context.appSvgs.graph,
            label: s.earnings,
            selected: currentIndex == 2,
            onTap: () => onTap(2),
          ),
          _NavItem(
            icon: context.appSvgs.profile,
            activeIcon: context.appSvgs.profileBold,
            label: s.profile,
            selected: currentIndex == 3,
            onTap: () => onTap(3),
          ),
        ],
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: _fabLift),
          child: Container(
            color: c.background,
            padding: EdgeInsets.fromLTRB(12, 6, 12, bottomGap),
            child: bar,
          ),
        ),
        Positioned(
          top: 6,
          left: 0,
          right: 0,
          child: Center(child: _CreateFab(onTap: () => context.push(AppRoutes.serviceForm))),
        ),
      ],
    );
  }
}

/// Markazdagi "+" tugmasi (dizayn `Create FAB`).
class _CreateFab extends StatelessWidget {
  final VoidCallback onTap;

  const _CreateFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Semantics(
      button: true,
      label: context.s.newShort,
      child: PressEffect(
        scale: 0.9,
        opacity: 1,
        child: GestureDetector(
          onTap: () {
            PressEffect.light();
            onTap();
          },
          child: Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment(-0.72, -0.72),
                end: Alignment(0.72, 0.72),
                colors: [AppColors.c60A5FA, AppColors.c1D4ED8],
              ),
              border: Border.all(
                color: isDark ? context.color.background : AppColors.cFFFFFF,
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.c2563EB.withValues(alpha: 0.32),
                  blurRadius: 18,
                  spreadRadius: -2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: AppSvgIcon(context.appSvgs.plusLine, size: 26, color: AppColors.cFFFFFF),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon;
  final String activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Ikonka ustidagi qizil son (yangi so'rovlar).
  final int badge;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final color = selected ? c.primary : c.textSecondary;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!selected) PressEffect.selection();
          onTap();
        },
        // Bosilganda ikonka ostidagi "pill" och ko'k rangga kiradi.
        child: PressEffect.builder(
          scale: 0.92,
          builder: (context, pressed) => SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 52,
                  height: 28,
                  decoration: BoxDecoration(
                    color: selected
                        ? c.primary.withValues(alpha: pressed ? 0.2 : 0.12)
                        : (pressed ? PressEffect.pressedColor(context) : Colors.transparent),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Badge(
                    isLabelVisible: badge > 0,
                    label: Text('$badge'),
                    offset: const Offset(-8, -2),
                    child: Center(
                      child: AppSvgIcon(selected ? activeIcon : icon, color: color, size: 22),
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appTextTheme.navLabel.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
