import '../../src.dart';

/// Dizayndagi `Card`: oq (tungida 1A2436) fon, 1px chegara, 16 radius,
/// 14 ichki bo'shliq va yumshoq soya.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Fon (standart — `surface`).
  final Color? color;

  /// Chegara rangi (standart — `border`).
  final Color? borderColor;
  final double borderWidth;

  /// `false` — soyasiz.
  final bool shadow;

  /// Soya rangi (standart — `cardShadow`).
  final Color? shadowColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 16,
    this.color,
    this.borderColor,
    this.borderWidth = 1,
    this.shadow = true,
    this.shadowColor,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor ?? c.border, width: borderWidth),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: shadowColor ?? c.cardShadow,
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: color ?? c.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
