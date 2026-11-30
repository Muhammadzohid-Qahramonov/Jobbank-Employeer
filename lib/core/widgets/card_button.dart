import '../../src.dart';

/// 44px balandlikdagi r14 tugma (dizayn `Button/Rad etish`, `Button/Qabul qilish`).
class CardButton extends StatelessWidget {
  final String label;
  final String? icon;
  final Color background;
  final Color foreground;
  final FontWeight weight;
  final bool loading;
  final VoidCallback? onTap;

  const CardButton({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    this.weight = FontWeight.w700,
    this.loading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressEffect(
      enabled: onTap != null && !loading,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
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
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 14,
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
