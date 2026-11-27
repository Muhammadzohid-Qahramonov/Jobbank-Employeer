import '../../src.dart';

/// Yangi dizayndagi oq karta (r24, `#0F1F4D` 6% yumshoq soya; tungi
/// rejimda hoshiyali). Bosh sahifa, so'rovlar va faol buyurtma kartalari.
class HomeCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? borderColor;
  final double borderWidth;

  const HomeCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.onTap,
    this.borderColor,
    this.borderWidth = 1,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final isDark = context.isDarkMode;
    final border = borderColor ?? (isDark ? c.border : null);
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(radius),
        border: border == null ? null : Border.all(color: border, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F1F4D).withValues(alpha: isDark ? 0.25 : 0.06),
            blurRadius: 18,
            spreadRadius: -2,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
