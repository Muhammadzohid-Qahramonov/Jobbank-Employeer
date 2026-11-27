import '../../src.dart';

/// Statik xarita ko'rinishi (dizayn: kulrang kvartallar, oq ko'chalar, yashil
/// park, ko'k marshrut va manzil belgisi). Haqiqiy xarita (Yandex MapKit)
/// ulanguncha o'rnini bosadi.
class MapPreview extends StatelessWidget {
  final double height;
  final double radius;

  /// Manzil belgisining o'lchami.
  final double pinSize;

  const MapPreview({super.key, this.height = 130, this.radius = 12, this.pinSize = 40});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final dark = context.isDarkMode;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _MapPainter(
                      ground: dark ? AppColors.c121A2B : AppColors.cF3F4F6,
                      block: dark ? AppColors.c1A2436 : AppColors.cE5E7EB,
                      road: dark ? AppColors.c253149 : AppColors.cFFFFFF,
                      park: (dark ? AppColors.c22C55E : AppColors.c16A34A).withValues(alpha: 0.22),
                      route: c.primary,
                    ),
                  ),
                ),
                Positioned(
                  left: w * 0.72 - pinSize / 2,
                  top: h * 0.2 - pinSize / 2,
                  child: Container(
                    width: pinSize,
                    height: pinSize,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: c.primary.withValues(alpha: 0.4),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: AppSvgIcon(context.appSvgs.location, size: pinSize * 0.5, color: AppColors.cFFFFFF),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  final Color ground;
  final Color block;
  final Color road;
  final Color park;
  final Color route;

  const _MapPainter({
    required this.ground,
    required this.block,
    required this.road,
    required this.park,
    required this.route,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);

    final blockPaint = Paint()..color = block;
    RRect r(double l, double t, double rw, double rh) => RRect.fromRectAndRadius(
          Rect.fromLTWH(w * l, h * t, w * rw, h * rh),
          const Radius.circular(8),
        );
    canvas.drawRRect(r(0.05, 0.08, 0.25, 0.32), blockPaint);
    canvas.drawRRect(r(0.62, 0.08, 0.30, 0.32), blockPaint);
    canvas.drawRRect(r(0.08, 0.6, 0.30, 0.32), blockPaint);
    canvas.drawRRect(r(0.6, 0.6, 0.34, 0.32), blockPaint);
    canvas.drawRect(Rect.fromLTWH(w * 0.33, h * 0.06, w * 0.1, h * 0.36), Paint()..color = park);

    final roadPaint = Paint()
      ..color = road
      ..strokeWidth = h * 0.08
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.47, 0), Offset(w * 0.47, h), roadPaint);
    canvas.drawLine(Offset(0, h * 0.5), Offset(w, h * 0.5), roadPaint);
    canvas.drawLine(Offset(0, h * 0.28), Offset(w, h * 0.65), roadPaint..strokeWidth = h * 0.05);

    final routePaint = Paint()
      ..color = route
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(w * 0.2, h * 0.82)
      ..lineTo(w * 0.2, h * 0.5)
      ..lineTo(w * 0.47, h * 0.5)
      ..lineTo(w * 0.47, h * 0.2)
      ..lineTo(w * 0.72, h * 0.2);
    canvas.drawPath(path, routePaint);
    canvas.drawCircle(Offset(w * 0.2, h * 0.82), 8, Paint()..color = AppColors.cFFFFFF);
    canvas.drawCircle(Offset(w * 0.2, h * 0.82), 5.5, Paint()..color = route);
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) =>
      old.ground != ground || old.route != route || old.block != block;
}
