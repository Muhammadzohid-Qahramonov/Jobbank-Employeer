import 'package:flutter/services.dart';
import 'package:liquidum/liquidum.dart' show GlassTabBar, GlassTabItem;

import '../../../../src.dart';

/// Pastki menyu — iOS 26 dagi kabi Liquid Glass tab bar (`liquidum` paketi,
/// Impeller shader'i bilan), mijoz ilovasi (Jobbank) bilan bir xil:
///
/// * Bosh sahifa · Buyurtmalar · [bo'sh] · Daromad · Profil — bitta shisha
///   kapsulada;
/// * "+" Yangi xizmat — o'rtadagi bo'sh slot ustida katta alohida shisha
///   doira ([_QuickOrb]), bardan [_orbRise] pt yuqoriga chiqib turadi.
///
/// [currentIndex] va [onTap] — menyu indekslari:
/// 0 Bosh · 1 Buyurtmalar · 2 "+" Yangi xizmat · 3 Daromad · 4 Profil.
/// "+" shell tabi emas — `onTap(2)` da shell alohida sahifa ochadi.
/// `Scaffold(extendBody: true)` bilan ishlatiladi — kontent bar ortidan o'tadi.
class UstaBottomNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const UstaBottomNav({super.key, required this.currentIndex, required this.onTap});

  /// "+" Yangi xizmat — menyu indeksi (bar'ning o'rtadagi sloti).
  static const int quick = 2;

  /// Shaderlarni oldindan yuklash — bar birinchi kadrdayoq chiqadi.
  static Future<void> precache() async {
    try {
      await GlassTabBar.precache();
    } catch (_) {
      // Impeller bo'lmagan rendererda — oddiy shisha bar (paket o'zi).
    }
  }

  @override
  State<UstaBottomNav> createState() => _UstaBottomNavState();
}

class _UstaBottomNavState extends State<UstaBottomNav> {
  static const int _quick = UstaBottomNav.quick;

  /// Bar balandligi (`GlassTabBar` bilan bir xil).
  static const double _barHeight = 62;

  /// "+" doirasi bardan shuncha yuqoriga chiqib turadi.
  static const double _orbRise = 10;

  /// `GlassTabBar` tablarni bir marta rasm qilib oladi va shisha orqali
  /// o'shani chizadi. Ustiga sahifa (bildirishnomalar, chat, buyurtma...)
  /// ochilganda o'tish animatsiyasi barni ham suradi; rasm shu paytda olinsa,
  /// qaytgach tablar surilgan holda qolib ketadi. Shuning uchun o'tish
  /// paytida shadersiz bar ko'rsatiladi, o'tish tugashi bilan liquid glass
  /// bar yangi kalit bilan qaytadan quriladi.
  int _generation = 0;
  Animation<double>? _animation;
  Animation<double>? _secondary;
  bool _wasSettled = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    _listen(route?.animation, _animation, (a) => _animation = a);
    _listen(route?.secondaryAnimation, _secondary, (a) => _secondary = a);
    _wasSettled = _settled;
  }

  void _listen(
    Animation<double>? next,
    Animation<double>? current,
    void Function(Animation<double>?) assign,
  ) {
    if (identical(next, current)) return;
    current?.removeStatusListener(_onStatus);
    next?.addStatusListener(_onStatus);
    assign(next);
  }

  /// Sahifa joyida turibdi: o'zi to'liq ochilgan va ustida o'tish yo'q.
  bool get _settled => (_animation?.isCompleted ?? true) && (_secondary?.isDismissed ?? true);

  void _onStatus(AnimationStatus status) {
    final settled = _settled;
    if (settled == _wasSettled || !mounted) return;
    setState(() {
      _wasSettled = settled;
      if (settled) _generation++;
    });
  }

  @override
  void dispose() {
    _animation?.removeStatusListener(_onStatus);
    _secondary?.removeStatusListener(_onStatus);
    super.dispose();
  }

  /// "+" ham (doira yoki linzani o'rtada qo'yib yuborish), tablar ham shu
  /// yerdan o'tadi; shell "+" uchun sahifa ochadi, qolganlari uchun tab.
  void _select(int index) {
    if (index == _quick) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    widget.onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final dark = context.isDarkMode;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // Bar ostida home indicator joyi (iOS 26 dagidek pastga yaqin).
    final bottomGap = safeBottom > 0 ? (safeBottom - 14).clamp(8.0, 40.0) : 12.0;
    // "Buyurtmalar" belgisi: yangi so'rovlar + chatdagi o'qilmagan xabarlar.
    final newRequests = context.select<OrdersBloc, int>((b) => b.state.newRequests.length);
    final unreadChats = context.select<ChatUnreadBloc, int>((b) => b.state.total);
    final pending = newRequests + unreadChats;
    final badge = pending > 0 ? (pending > 99 ? '99+' : '$pending') : null;

    // "+" — tab emas (alohida sahifa ochiladi), shuning uchun bar'da
    // tanlangan bo'lib qolmaydi: tanlov joriy tabda qoladi.
    final current = widget.currentIndex == _quick ? 0 : widget.currentIndex;

    final items = <_NavItem>[
      _NavItem(context.appSvgs.home, context.appSvgs.homeBold, s.home),
      _NavItem(context.appSvgs.document, context.appSvgs.document, s.orders, badge: badge),
      const _NavItem('', '', ''), // "+" — doira ostidagi bo'sh slot.
      _NavItem(context.appSvgs.graph, context.appSvgs.graph, s.earnings),
      _NavItem(context.appSvgs.profile, context.appSvgs.profileBold, s.profile),
    ];

    Widget icon(String path) => AppSvgIcon(path, size: 24);
    const blank = SizedBox(width: 24, height: 24);

    // Sahifa o'tishi paytida shaderli bar chizilmaydi: u orqa fonni ekran
    // koordinatalarida o'qiydi, sahifa esa siljib turadi — bar buziladi.
    // O'rniga bir xil ko'rinishdagi oddiy shisha bar.
    final Widget bar = !_wasSettled
        ? _StaticGlassBar(items: items, selected: current, selectedColor: c.primary)
        : GlassTabBar(
            // O'tish tugagach yangi kalit — bar tablar rasmini qayta oladi.
            key: ValueKey(_generation),
            selectedIndex: current,
            onSelected: _select,
            // Joriy tabni qayta bosish — tabning boshiga qaytish.
            onReselected: widget.onTap,
            brightness: dark ? Brightness.dark : Brightness.light,
            adaptive: false,
            selectedColor: c.primary,
            labelStyle: const TextStyle(fontFamily: AppTextStyles.fontFamily),
            items: [
              for (var i = 0; i < items.length; i++)
                i == _quick
                    ? const GlassTabItem(icon: blank, label: '')
                    : GlassTabItem(
                        icon: icon(items[i].icon),
                        selectedIcon: icon(items[i].selectedIcon),
                        label: items[i].label,
                        badge: items[i].badge,
                      ),
            ],
          );

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomGap),
      // Doira bosilishi uchun Stack chegarasi ichida bo'lishi kerak —
      // umumiy balandlikka [_orbRise] qo'shilgan.
      child: SizedBox(
        height: _barHeight + _orbRise,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(left: 0, right: 0, bottom: 0, height: _barHeight, child: bar),
            Align(
              alignment: Alignment.topCenter,
              child: _QuickOrb(
                label: s.newShort,
                // Rang o'zgarmagan — avvalgidek brend rangi.
                icon: AppSvgIcon(context.appSvgs.plusLine, size: 30, color: c.primary),
                onTap: () => _select(_quick),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final String icon;
  final String selectedIcon;
  final String label;
  final String? badge;

  const _NavItem(this.icon, this.selectedIcon, this.label, {this.badge});
}

/// "+" Yangi xizmat — bar o'rtasidagi katta shisha doira. Bosilganda UIKit
/// shisha tugmasidek shishib chiqadi, qo'yib yuborilganda prujinadek qaytadi.
class _QuickOrb extends StatefulWidget {
  final String label;
  final Widget icon;
  final VoidCallback onTap;

  const _QuickOrb({required this.label, required this.icon, required this.onTap});

  static const double size = 62;

  @override
  State<_QuickOrb> createState() => _QuickOrbState();
}

class _QuickOrbState extends State<_QuickOrb> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 79 / _QuickOrb.size : 1,
          duration: Duration(milliseconds: _down ? 220 : 380),
          curve: _down ? Curves.easeOutCubic : Curves.easeOutBack,
          child: GlassSurface(
            circle: true,
            opacity: dark ? 0.55 : 0.72,
            blur: 12,
            child: SizedBox.square(
              dimension: _QuickOrb.size,
              child: Center(child: widget.icon),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sahifa o'tishi paytidagi bar: `GlassTabBar` bilan bir xil o'lchamlar
/// (62 pt balandlik, 4 pt ichki chekka, 10 pt yozuvlar), shadersiz — oddiy
/// shisha. O'rtadagi slot bo'sh — ustida "+" doirasi turadi.
class _StaticGlassBar extends StatelessWidget {
  final List<_NavItem> items;
  final int selected;
  final Color selectedColor;

  const _StaticGlassBar({
    required this.items,
    required this.selected,
    required this.selectedColor,
  });

  static const double _height = 62;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    // UIKit'ning tanlanmagan rangi (GlassTabBar bilan bir xil).
    final normal = dark ? const Color(0xFFF3F3F3) : const Color(0xFF191919);
    return SizedBox(
      height: _height,
      child: GlassSurface(
        borderRadius: BorderRadius.circular(_height / 2),
        opacity: dark ? 0.55 : 0.72,
        blur: 12,
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: i == UstaBottomNav.quick
                    ? const SizedBox.shrink()
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          color: i == selected
                              ? (dark ? AppColors.cFFFFFF : AppColors.c000000)
                                  .withValues(alpha: dark ? 0.12 : 0.06)
                              : AppColors.transparent,
                          borderRadius: BorderRadius.circular(27),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Badge(
                              isLabelVisible: items[i].badge != null,
                              label: Text(items[i].badge ?? ''),
                              child: AppSvgIcon(
                                i == selected ? items[i].selectedIcon : items[i].icon,
                                size: 24,
                                color: i == selected ? selectedColor : normal,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              items[i].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 10,
                                height: 1.2,
                                letterSpacing: 0.1,
                                fontWeight: i == selected ? FontWeight.w600 : FontWeight.w500,
                                color: i == selected ? selectedColor : normal,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
