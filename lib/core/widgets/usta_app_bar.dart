import 'package:flutter/services.dart';

import '../../src.dart';

/// Liquid Glass navigation bar (iOS 26 uslubi) — mijoz ilovasidagi
/// `JobbankAppBar` bilan bir xil:
///
/// * panel — shisha (ortidan o'tayotgan kontent xiralashadi), pastda
///   ingichka chiziq;
/// * "orqaga" — shisha doira;
/// * o'ngdagi tugmalar ([actions]) — bitta shisha kapsulada.
///
/// `AppBar` o'rniga ishlatiladi (asosiy parametrlari bir xil). Kontent
/// panel ortidan o'tishi uchun sahifada `Scaffold(extendBodyBehindAppBar:
/// true)` va ro'yxatning yuqori bo'shlig'iga [UstaAppBar.topInset]
/// qo'shiladi; scroll bo'lmaydigan holatlar — [BelowAppBar] ichida.
class UstaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final List<Widget>? actions;

  /// Berilsa — "orqaga" o'rniga shu element (shisha doira ichida).
  final Widget? leading;

  /// Berilsa — "orqaga" tugmasi shu amalni bajaradi.
  final VoidCallback? onBack;
  final bool automaticallyImplyLeading;
  final bool centerTitle;
  final double? titleSpacing;

  const UstaAppBar({
    super.key,
    this.title,
    this.actions,
    this.leading,
    this.onBack,
    this.automaticallyImplyLeading = true,
    this.centerTitle = true,
    this.titleSpacing,
  });

  /// Panel egallagan balandlik (status bar + panel): kontent shu masofadan
  /// boshlanadi. Sahifaning `context`i bilan ham, body ichidagi `context`
  /// bilan ham bir xil qiymat beradi (body ichida `extendBodyBehindAppBar`
  /// `padding.top`ga panelning to'liq balandligini yozadi).
  static double topInset(BuildContext context) {
    final padding = MediaQuery.paddingOf(context).top;
    final view = MediaQuery.viewPaddingOf(context).top;
    return padding > view ? padding : padding + kToolbarHeight;
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final dark = context.isDarkMode;
    final route = ModalRoute.of(context);
    final canPop = onBack != null || (automaticallyImplyLeading && (route?.impliesAppBarDismissal ?? false));
    final items = [...?actions];

    Widget? lead;
    if (leading != null) {
      lead = GlassCircle(child: leading!);
    } else if (canPop) {
      lead = AppBackButton(onTap: onBack);
    }

    return AppBar(
      centerTitle: centerTitle,
      titleSpacing: titleSpacing,
      // Shisha fon flexibleSpace'da; AppBar'ning o'z rangi va soyasi yo'q.
      backgroundColor: AppColors.transparent,
      surfaceTintColor: AppColors.transparent,
      shadowColor: AppColors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      flexibleSpace: _GlassBarBackground(dividerColor: c.border),
      // Fon shaffof — status bar ikonkalari rangi mavzuga qarab aniq beriladi.
      systemOverlayStyle: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: AppColors.transparent),
      leadingWidth: lead == null ? null : 60,
      leading: lead == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Center(child: lead),
            ),
      title: title,
      actions: items.isEmpty
          ? null
          : [
              Center(
                child: GlassOutline(
                  borderRadius: BorderRadius.circular(22),
                  child: GlassSurface(
                  borderRadius: BorderRadius.circular(22),
                  opacity: dark ? 0.45 : 0.55,
                  blur: 0,
                  shadow: false,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: SizedBox(
                    height: 44,
                    child: IconButtonTheme(
                      data: IconButtonThemeData(
                        style: IconButton.styleFrom(
                          minimumSize: const Size(40, 40),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: items),
                    ),
                  ),
                ),
                ),
              ),
              const SizedBox(width: 12),
            ],
    );
  }
}

/// Panel foni: blur + yarim shaffof rang, pastda ingichka chiziq.
class _GlassBarBackground extends StatelessWidget {
  final Color dividerColor;

  const _GlassBarBackground({required this.dividerColor});

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      opacity: context.isDarkMode ? 0.55 : 0.62,
      blur: 20,
      shadow: false,
      rim: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: dividerColor.withValues(alpha: 0.6), width: 0.5),
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// Panel ustidagi shisha tugmalar (doira, kapsula) uchun ingichka chegara va
/// yumshoq soya: shisha shaffof bo'lgani uchun oq sahifada ko'rinmay, rangli
/// fonda esa ko'rinib qolardi. Endi har qanday fonda (oq, ko'k, xarita,
/// qorong'i) bir xil ko'rinadi; shaffoflik o'zgarmaydi.
class GlassOutline extends StatelessWidget {
  final Widget child;

  /// Berilmasa — doira.
  final BorderRadius? borderRadius;

  const GlassOutline({super.key, required this.child, this.borderRadius});

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final shape = borderRadius == null ? BoxShape.circle : BoxShape.rectangle;
    return Container(
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: AppColors.c0F1729.withValues(alpha: dark ? 0.30 : 0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        shape: shape,
        borderRadius: borderRadius,
        border: Border.all(color: context.color.border.withValues(alpha: dark ? 0.6 : 0.9), width: 0.75),
      ),
      child: child,
    );
  }
}

/// 44×44 shisha doira (ichiga ixtiyoriy element). Butun ilovada bir xil:
/// "orqaga", qidiruv va boshqa panel tugmalari.
class GlassCircle extends StatelessWidget {
  final Widget child;
  final double size;

  const GlassCircle({super.key, required this.child, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return GlassOutline(
      child: GlassSurface(
        circle: true,
        opacity: context.isDarkMode ? 0.45 : 0.55,
        blur: 0,
        shadow: false,
        child: SizedBox.square(dimension: size, child: Center(child: child)),
      ),
    );
  }
}

/// "Orqaga" tugmasi — butun ilovada bitta: shisha doira ([GlassIconButton]).
/// [UstaAppBar] o'zi qo'yadi; panelsiz sahifalarda (xarita ustida, kamera)
/// to'g'ridan-to'g'ri ishlatiladi. [icon] — "yopish" (✕) kerak bo'lsa.
class AppBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  final String? icon;
  final Color? color;

  const AppBackButton({super.key, this.onTap, this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return GlassIconButton(
      icon: icon ?? context.appSvgs.arrowLeft,
      color: color,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onTap: onTap ?? () => Navigator.maybePop(context),
    );
  }
}

/// Shisha doira tugma (← orqaga, 🔔 va h.k.).
class GlassIconButton extends StatelessWidget {
  final String icon;
  final String? tooltip;
  final VoidCallback onTap;
  final Color? color;
  final double size;

  /// Ikonka ustidagi belgi (masalan o'qilmaganlar soni).
  final Widget? badge;

  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.color,
    this.size = 44,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    Widget button = PressEffect(
      scale: 0.9,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: GlassCircle(
          size: size,
          child: AppSvgIcon(icon, size: 22, color: color ?? context.color.textPrimary),
        ),
      ),
    );
    if (badge != null) {
      button = Stack(clipBehavior: Clip.none, children: [button, Positioned(right: -2, top: -2, child: badge!)]);
    }
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// AppBar ortiga o'tmaydigan kontent (yuklanish, bo'sh holat, xato,
/// qotirilgan sarlavha) — panel ostidan boshlanadi.
/// `Scaffold(extendBodyBehindAppBar: true)` bilan ishlatiladi.
class BelowAppBar extends StatelessWidget {
  final Widget child;

  const BelowAppBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: UstaAppBar.topInset(context)),
        child: child,
      );
}
