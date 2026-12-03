import '../../src.dart';

/// 44px balandlikdagi kartochka tugmasi (dizayn `Button` komponenti: r12,
/// 15/600, ikonka bilan oraliq 8; `Button/Rad etish`, `Button/Qabul qilish`).
class CardButton extends StatelessWidget {
  final String label;
  final String? icon;
  final Color background;
  final Color foreground;
  final FontWeight weight;
  final bool loading;
  final VoidCallback? onTap;

  /// Hoshiya rangi — "Outline" uslubi (shaffof fon + 1.2 hoshiya).
  final Color? borderColor;

  const CardButton({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    this.weight = FontWeight.w600,
    this.loading = false,
    this.onTap,
    this.borderColor,
  });

  /// "Outline": shaffof fon, asosiy rangdagi hoshiya va matn.
  factory CardButton.outline({
    Key? key,
    required BuildContext context,
    required String label,
    String? icon,
    VoidCallback? onTap,
  }) {
    final primary = context.color.primary;
    return CardButton(
      key: key,
      label: label,
      icon: icon,
      background: Colors.transparent,
      foreground: primary,
      borderColor: primary,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PressEffect(
      enabled: onTap != null && !loading,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: borderColor == null ? BorderSide.none : BorderSide(color: borderColor!, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: foreground.withValues(alpha: 0.14),
          highlightColor: foreground.withValues(alpha: 0.06),
          child: SizedBox(
            height: 44,
            child: Center(
              child: loading
                  ? SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          AppSvgIcon(icon!, size: 18, color: foreground),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 15,
                              fontWeight: weight,
                              color: foreground,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
