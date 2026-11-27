import '../../src.dart';

/// "Xizmat narxi ........ 100 000 so'm" qatori.
class KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final double fontSize;
  final Color? valueColor;

  const KeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.fontSize = 14,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              color: c.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: valueColor ?? c.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// Ikonka + matn qatori ("📍 Chilonzor 9-kv, 12-uy · 2.4 km").
class IconTextRow extends StatelessWidget {
  final String icon;
  final String text;
  final TextStyle? style;
  final Color? iconColor;
  final int? maxLines;

  const IconTextRow({
    super.key,
    required this.icon,
    required this.text,
    this.style,
    this.iconColor,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSvgIcon(icon, size: 18, color: iconColor ?? c.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: style ??
                TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 14,
                  height: 19 / 14,
                  fontWeight: FontWeight.w500,
                  color: c.textPrimary,
                ),
          ),
        ),
      ],
    );
  }
}
