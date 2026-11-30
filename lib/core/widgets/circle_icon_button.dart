import '../../src.dart';

/// Dumaloq rangli ikonka tugmasi (dizayn: 📞 yashil, 🗺 ko'k, ✉ ko'k).
/// Fon — [color] 12%.
class CircleIconButton extends StatelessWidget {
  final String icon;
  final Color color;
  final double size;
  final double? iconSize;
  final VoidCallback? onTap;

  /// Fon rangi (standart — [color] 12%).
  final Color? background;

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
    this.iconSize,
    this.onTap,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    return PressEffect(
      enabled: onTap != null,
      scale: 0.9,
      child: Material(
        color: background ?? color.withValues(alpha: 0.12),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap ?? () {},
          splashColor: color.withValues(alpha: 0.18),
          highlightColor: color.withValues(alpha: 0.08),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: AppSvgIcon(icon, size: iconSize ?? size * 0.45, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rangli fonli kvadrat ikonka qutisi (statistika, menyu qatorlari).
class TintedIconBox extends StatelessWidget {
  final String icon;
  final Color color;
  final double size;
  final double radius;
  final double? iconSize;

  /// Fon (standart — [color] 12%).
  final Color? background;

  const TintedIconBox({
    super.key,
    required this.icon,
    required this.color,
    this.size = 36,
    this.radius = 10,
    this.iconSize,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: AppSvgIcon(icon, size: iconSize ?? size * 0.52, color: color),
    );
  }
}
