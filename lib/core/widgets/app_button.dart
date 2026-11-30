import '../../src.dart';

/// Dizayndagi tugma turlari.
enum AppButtonVariant {
  /// Ko'k fon, oq matn.
  primary,

  /// Och ko'k fon (`primaryLight`), ko'k matn.
  tonal,

  /// Ko'k hoshiya, ko'k matn.
  outline,

  /// Qizil hoshiya (50%), qizil matn — "Bekor qilish".
  danger,

  /// Sariq fon (14%), sariq matn — "Baholash".
  warning,

  /// Kulrang fon, ikkinchi darajali matn — "Xabar berish".
  neutral,

  /// To'liq sariq fon, to'q matn — bildirishnomadagi "Baholash".
  warningSolid,

  /// To'liq qizil fon, oq matn — tezkor buyurtmani "Qabul qilish", "Rad etish".
  dangerSolid,

  /// To'liq yashil fon, oq matn — "Tugatish".
  success,

  /// Kulrang fon, asosiy (qora) matn — "Tahrirlash", "Yana xizmat qo'shish".
  secondary,

  /// Och qizil fon (8%), qizil matn — "O'chirish" (E4.6).
  dangerSoft,
}

/// Umumiy tugma (dizayn: `Button/*`). Balandlik bo'yicha matn o'lchami:
/// 48+ → 15/600, 40 → 13/600, 36 → 12/600.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final String? icon;
  final AppButtonVariant variant;
  final double height;

  /// `true` — butun kenglikni egallaydi.
  final bool expand;
  final bool loading;

  /// Matn o'lchamini qo'lda berish (standart — balandlikka qarab).
  final double? fontSize;

  /// Burchak radiusi (standart — 12).
  final double? radius;

  /// Ichki gorizontal bo'shliq (standart — balandlikka qarab 20 yoki 12).
  /// Tor tugmalarda (dialoglar) matn sig'ishi uchun kichraytiriladi.
  final double? horizontalPadding;

  const AppButton({
    super.key,
    this.fontSize,
    this.radius,
    this.horizontalPadding,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.height = 50,
    this.expand = false,
    this.loading = false,
  });

  const AppButton.tonal({
    super.key,
    this.fontSize,
    this.radius,
    this.horizontalPadding,
    required this.label,
    this.onPressed,
    this.icon,
    this.height = 50,
    this.expand = false,
    this.loading = false,
  }) : variant = AppButtonVariant.tonal;

  const AppButton.outline({
    super.key,
    this.fontSize,
    this.radius,
    this.horizontalPadding,
    required this.label,
    this.onPressed,
    this.icon,
    this.height = 50,
    this.expand = false,
    this.loading = false,
  }) : variant = AppButtonVariant.outline;

  const AppButton.danger({
    super.key,
    this.fontSize,
    this.radius,
    this.horizontalPadding,
    required this.label,
    this.onPressed,
    this.icon,
    this.height = 50,
    this.expand = false,
    this.loading = false,
  }) : variant = AppButtonVariant.dangerSolid;

  const AppButton.success({
    super.key,
    this.fontSize,
    this.radius,
    this.horizontalPadding,
    required this.label,
    this.onPressed,
    this.icon,
    this.height = 50,
    this.expand = false,
    this.loading = false,
  }) : variant = AppButtonVariant.success;

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    Color bg;
    Color fg;
    BorderSide? side;
    switch (variant) {
      case AppButtonVariant.primary:
        bg = c.primary;
        fg = c.onPrimary;
      case AppButtonVariant.tonal:
        bg = c.primaryLight;
        fg = c.primary;
      case AppButtonVariant.outline:
        bg = Colors.transparent;
        fg = c.primary;
        side = BorderSide(color: c.primary, width: 1.2);
      case AppButtonVariant.danger:
        bg = Colors.transparent;
        fg = c.danger;
        side = BorderSide(color: c.danger.withValues(alpha: 0.5));
      case AppButtonVariant.warning:
        bg = c.warning.withValues(alpha: 0.14);
        fg = c.warning;
      case AppButtonVariant.neutral:
        bg = c.surfaceSecondary;
        fg = c.textSecondary;
      case AppButtonVariant.warningSolid:
        bg = c.warning;
        fg = AppColors.c111827;
      case AppButtonVariant.dangerSolid:
        bg = c.danger;
        fg = AppColors.cFFFFFF;
      case AppButtonVariant.success:
        bg = AppColors.c16A34A;
        fg = AppColors.cFFFFFF;
      case AppButtonVariant.secondary:
        bg = c.surfaceSecondary;
        fg = c.textPrimary;
      case AppButtonVariant.dangerSoft:
        bg = c.danger.withValues(alpha: 0.08);
        fg = c.danger;
    }
    final fontSize = this.fontSize ?? (height >= 44 ? 15.0 : (height >= 40 ? 13.0 : 12.0));
    final iconSize = height >= 44 ? 20.0 : 16.0;
    final disabled = onPressed == null || loading;

    Widget child = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                AppSvgIcon(icon!, size: iconSize, color: fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
            ],
          );

    final button = Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: radius == null
            ? context.radius.button
            : BorderRadius.circular(radius!),
        side: side ?? BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: disabled ? null : onPressed,
        splashColor: fg.withValues(alpha: 0.14),
        highlightColor: fg.withValues(alpha: 0.06),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding ?? (height >= 44 ? 20 : 12)),
          child: Center(widthFactor: 1, child: child),
        ),
      ),
    );

    return Opacity(
      opacity: onPressed == null && !loading ? 0.5 : 1,
      child: PressEffect(
        enabled: !disabled,
        child: SizedBox(
          height: height,
          width: expand ? double.infinity : null,
          child: button,
        ),
      ),
    );
  }
}
