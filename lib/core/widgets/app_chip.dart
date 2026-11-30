import '../../src.dart';

/// Dizayndagi `Chip` (Selected=On/Off): tanlangani ko'k fonda oq matn,
/// boshqasi oq fonda hoshiya bilan. 13/500, padding 8×14, radius 20.
class AppChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final String? icon;

  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final fg = selected ? c.onPrimary : c.textPrimary;
    return GestureDetector(
      onTap: onTap,
      // Bosilganda tanlanmagan chip och ko'k fon va ko'k hoshiyaga o'tadi.
      child: PressEffect.builder(
        enabled: onTap != null,
        scale: 0.95,
        builder: (context, pressed) {
          final active = pressed && !selected;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? c.primary : (active ? PressEffect.pressedColor(context) : c.surface),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: selected || active ? c.primary : c.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  AppSvgIcon(icon!, size: 16, color: selected ? fg : (active ? c.primary : c.hint)),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 13,
                    height: 17 / 13,
                    fontWeight: FontWeight.w500,
                    color: active ? c.primary : fg,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Bottom sheet sarlavhasi (dizayn: "Filtr ……… Tozalash" yoki "Til ……… ✕").
class SheetHeader extends StatelessWidget {
  final String title;

  /// O'ng tomondagi matnli tugma (masalan "Tozalash").
  final String? action;
  final VoidCallback? onAction;

  /// `true` — o'ng tomonda ✕ (yopish) tugmasi.
  final bool showClose;

  const SheetHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
    this.showClose = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      children: [
        Expanded(
          child: Text(title, style: context.textTheme.titleLarge),
        ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: context.appTextTheme.labelLarge.copyWith(color: c.primary),
            ),
          ),
        if (showClose)
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: AppSvgIcon(context.appSvgs.closeSmall, size: 22, color: c.textSecondary),
          ),
      ],
    );
  }
}
