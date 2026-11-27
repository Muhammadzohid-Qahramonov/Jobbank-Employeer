import '../../src.dart';

/// Dizayn: `Status` — nuqta + matn, rangli 12% fon ("● Biriktirildi").
class StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  /// `false` — nuqtasiz.
  final bool dot;

  /// Nuqta o'rnida ikonka (masalan ✓).
  final String? icon;

  /// Fon rangi (standart — [color] 12%).
  final Color? background;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.dot = true,
    this.icon,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 4, 10, 4),
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppSvgIcon(icon!, size: 12, color: color),
            const SizedBox(width: 5),
          ] else if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 12,
              height: 15 / 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
