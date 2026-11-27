import '../../src.dart';

/// SVG ikonka — `Icon` ning o'rnini bosuvchi.
///
/// Rang va o'lcham berilmasa, `Icon` kabi atrofdagi [IconTheme] dan olinadi
/// (IconButton, ListTile, InputDecoration prefix/suffix, tugmalar ichida
/// avtomatik to'g'ri rangga bo'yaladi).
///
/// ```dart
/// AppSvgIcon(context.appSvgs.home)
/// AppSvgIcon(context.appSvgs.heartBold, color: context.color.favorite, size: 20)
/// ```
class AppSvgIcon extends StatelessWidget {
  final String path;
  final double? size;
  final Color? color;

  /// `false` bo'lsa SVG o'z ranglari bilan chiziladi (ko'p rangli ikonkalar uchun).
  final bool tint;
  final String? semanticLabel;

  const AppSvgIcon(
    this.path, {
    super.key,
    this.size,
    this.color,
    this.tint = true,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final iconSize = size ?? iconTheme.size ?? 24;
    final iconColor = color ?? iconTheme.color ?? context.color.icon;
    final opacity = iconTheme.opacity ?? 1;

    // `Icon` kabi: tashqi konteyner kattaroq bo'lsa ham ikonka o'z o'lchamida
    // markazda qoladi (Center cheklovlarni bo'shatadi).
    return SizedBox.square(
      dimension: iconSize,
      child: Center(
        child: SvgPicture.asset(
          path,
          width: iconSize,
          height: iconSize,
          semanticsLabel: semanticLabel,
          colorFilter: tint
              ? ColorFilter.mode(
                  opacity < 1 ? iconColor.withValues(alpha: iconColor.a * opacity) : iconColor,
                  BlendMode.srcIn,
                )
              : null,
        ),
      ),
    );
  }
}
