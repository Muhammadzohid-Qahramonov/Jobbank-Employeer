import '../../src.dart';

/// Yuklangan rasm o'rnidagi rangli kvadrat (statik rejimda rasm o'rniga).
class PhotoPlaceholderTile extends StatelessWidget {
  final double size;
  final Color color;

  const PhotoPlaceholderTile({super.key, this.size = 96, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: AppSvgIcon(context.appSvgs.image, size: size * 0.26, color: color),
    );
  }
}

/// "Qo'shish" — uzuq chiziqli kvadrat (kamera ikonkasi bilan).
class PhotoAddTile extends StatelessWidget {
  final double size;
  final VoidCallback? onTap;

  const PhotoAddTile({super.key, this.size = 96, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: DashedBorderPainter(color: c.primary.withValues(alpha: 0.6), radius: 14),
        child: SizedBox.square(
          dimension: size,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppSvgIcon(context.appSvgs.camera, size: 22, color: c.primary),
              const SizedBox(height: 6),
              Text(
                context.s.add,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: c.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Katta yuklash bloki (dizayn E1.7): uzuq chiziqli, och ko'k fon, markazda
/// oq doira ichida kamera, sarlavha va izoh.
class UploadBox extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const UploadBox({super.key, required this.title, required this.subtitle, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: DashedBorderPainter(color: c.primary.withValues(alpha: 0.5), radius: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: c.primaryLight.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
                child: AppSvgIcon(context.appSvgs.camera, size: 20, color: c.primary),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.appTextTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: context.appTextTheme.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
