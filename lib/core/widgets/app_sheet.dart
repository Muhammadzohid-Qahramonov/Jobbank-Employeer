import '../../src.dart';

/// Pastdan chiquvchi oynani ochadi (dizayn E10 · "Bottom sheetlar"):
/// yuqori burchaklar 24, orqa fon — 0A0F1C 55%. Fon — Liquid Glass
/// ([GlassSurface.sheet], mijoz ilovasidagi kabi): ostidagi sahifa xira
/// ko'rinib turadi. Ichiga odatda [AppSheetBody] beriladi.
///
/// Klaviatura ochilsa butun oyna klaviatura USTIGA ko'tariladi (matn
/// maydonlari ekran pastida qolib ketmaydi), yuqorisi status bar ostiga
/// kirmaydi. Ichkaridagi kontent uchun `viewInsets` olib tashlanadi —
/// oynalar o'zi alohida bo'sh joy qo'shmasin (ikki marta bo'lmasin).
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isDismissible = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    showDragHandle: false,
    backgroundColor: AppColors.transparent,
    elevation: 0,
    barrierColor: AppColors.c0A0F1C.withValues(alpha: 0.55),
    clipBehavior: Clip.none,
    builder: (sheetContext) => KeyboardLift(
      child: GlassSurface.sheet(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Builder(builder: builder),
      ),
    ),
  );
}

/// Bottom sheet'ni klaviatura balandligiga ko'taradi va ichkaridagi kontent
/// uchun `viewInsets` ni olib tashlaydi ([showAppSheet], [showGlassSheet]).
class KeyboardLift extends StatelessWidget {
  final Widget child;

  const KeyboardLift({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: MediaQuery.removeViewInsets(context: context, removeBottom: true, child: child),
    );
  }
}

/// Bottom sheet tarkibi: tutqich (40×4), sarlavha (20/700), izoh (13/400)
/// va elementlar orasida [gap] bo'shliq. Klaviatura ochilganda yuqoriga
/// suriladi, juda baland bo'lsa — aylantiriladi.
class AppSheetBody extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final List<Widget> children;
  final double gap;

  /// Sarlavha o'rniga (yoki uning ustida) maxsus blok — masalan, E10.5 dagi
  /// mijoz avatari.
  final Widget? header;

  const AppSheetBody({
    super.key,
    this.title,
    this.subtitle,
    this.header,
    required this.children,
    this.gap = 10,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final media = MediaQuery.of(context);
    final items = <Widget>[
      Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(color: c.border, borderRadius: BorderRadius.circular(2)),
        ),
      ),
      if (header != null) header!,
      if (title != null)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title!,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 20,
                height: 24 / 20,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 13,
                  height: 18 / 13,
                  color: c.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ...children,
    ];
    final safeBottom = media.viewInsets.bottom > 0 ? 0.0 : media.padding.bottom;
    final bottom = safeBottom + 8 > 30 ? safeBottom + 8 : 30.0;
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.9),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 10, 20, bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) SizedBox(height: i == 1 ? 10 : gap),
                items[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// O'ng tomondagi belgi turi.
enum SheetTileTrailing { arrow, radio, none }

/// Bottom sheet'dagi amal / tanlov qatori (dizayn: `Action/*`):
/// 1px hoshiya, radius 14, ichki bo'shliq 14; chapda 40×40 rangli ikonka
/// qutisi, o'ngda "›" yoki radio. Tanlangani — och ko'k fon va ko'k hoshiya.
class SheetActionTile extends StatelessWidget {
  final String title;
  final String? subtitle;

  /// Chapdagi ikonka (40×40 quti, [color] 12% fonda).
  final String? icon;
  final Color? color;

  /// [icon] o'rniga maxsus element (bayroq, ilova belgisi, radio).
  final Widget? leading;
  final Color? titleColor;
  final SheetTileTrailing trailing;
  final bool selected;
  final VoidCallback? onTap;

  /// Chapda radio tugma ([SheetActionTile.choice]).
  final bool radioLeading;

  const SheetActionTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.color,
    this.leading,
    this.titleColor,
    this.trailing = SheetTileTrailing.arrow,
    this.selected = false,
    this.onTap,
  }) : radioLeading = false;

  /// Chapda radio, sarlavha — ixcham (52px) tanlov qatori (dizayn E10.4).
  const SheetActionTile.choice({
    super.key,
    required this.title,
    required this.selected,
    this.onTap,
  })  : subtitle = null,
        icon = null,
        color = null,
        leading = null,
        titleColor = null,
        trailing = SheetTileTrailing.none,
        radioLeading = true;

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final tint = color ?? c.primary;
    Widget? lead = leading;
    if (radioLeading) {
      lead = AppRadio(selected: selected);
    } else if (lead == null && icon != null) {
      lead = SheetIconBox(icon: icon!, color: tint);
    }
    return Material(
      color: selected ? c.primaryLight : c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? c.primary : c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              if (lead != null) ...[lead, const SizedBox(width: 14)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 15,
                        height: 18 / 15,
                        fontWeight: FontWeight.w600,
                        color: titleColor ?? c.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 12,
                          height: 15 / 12,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              switch (trailing) {
                SheetTileTrailing.arrow => Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: AppSvgIcon(context.appSvgs.arrowRight, size: 18, color: c.hint),
                  ),
                SheetTileTrailing.radio => Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: AppRadio(selected: selected),
                  ),
                SheetTileTrailing.none => const SizedBox.shrink(),
              },
            ],
          ),
        ),
      ),
    );
  }
}

/// 40×40 rangli ikonka qutisi (radius 12, rang 12% fonda).
class SheetIconBox extends StatelessWidget {
  final String icon;
  final Color color;
  final double size;

  const SheetIconBox({super.key, required this.icon, required this.color, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: AppSvgIcon(icon, size: size / 2, color: color),
    );
  }
}

/// Bottom sheet ostidagi yonma-yon ikki tugma (52px).
class SheetButtonsRow extends StatelessWidget {
  final Widget left;
  final Widget right;

  const SheetButtonsRow({super.key, required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: left),
        const SizedBox(width: 10),
        Expanded(child: right),
      ],
    );
  }
}
