import '../../../../src.dart';

/// Tanishtiruv sahifalaridagi to'lqin (dizayn E0.5–E0.7: `Waves`):
/// ko'k gradientli to'lqin va uning ostidagi oq fon. 390×(hero) o'lchamiga
/// moslab chiziladi.
class OnboardingWaves extends StatelessWidget {
  const OnboardingWaves({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WavesPainter(
        background: context.color.background,
        highlight: context.color.background.withValues(alpha: 0.95),
      ),
      size: Size.infinite,
    );
  }
}

class _WavesPainter extends CustomPainter {
  final Color background;
  final Color highlight;

  _WavesPainter({required this.background, required this.highlight});

  @override
  void paint(Canvas canvas, Size size) {
    // Dizayn 390×410 maydon uchun chizilgan — eniga moslab masshtablanadi.
    final sx = size.width / 390;
    final sy = size.height / 410;
    Offset p(double x, double y) => Offset(x * sx, y * sy);

    // Oq qism: chap tomondan pastga egilib, o'ngda yuqoriga ko'tariladi.
    final white = Path()
      ..moveTo(p(0, 343).dx, p(0, 343).dy)
      ..quadraticBezierTo(p(135, 376).dx, p(135, 376).dy, p(270, 385).dx, p(270, 385).dy)
      ..cubicTo(p(350, 386).dx, p(350, 386).dy, p(390, 356).dx, p(390, 356).dy, p(390, 311).dx, p(390, 311).dy)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    // Ko'k to'lqin (270×103).
    final blue = Path()
      ..moveTo(p(0, 282).dx, p(0, 282).dy)
      ..cubicTo(p(80, 296).dx, p(80, 296).dy, p(180, 352).dx, p(180, 352).dy, p(270, 385).dx, p(270, 385).dy)
      ..cubicTo(p(180, 381).dx, p(180, 381).dy, p(80, 366).dx, p(80, 366).dy, p(0, 343).dx, p(0, 343).dy)
      ..close();

    final blueRect = Rect.fromLTWH(0, p(0, 282).dy, 270 * sx, 103 * sy);
    canvas.drawPath(
      blue,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-1.24, -0.06),
          end: Alignment(0.64, 0.42),
          colors: [Color(0xFF1D5EF0), Color(0xFF3B82F6), Color(0xFF7CB6FB), Color(0xFFA5CDFD)],
          stops: [0, 0.45, 0.8, 1],
        ).createShader(blueRect),
    );
    canvas.drawPath(white, Paint()..color = background);
    // Oq qismning yuqori chetidagi ingichka chiziq.
    final edge = Path()
      ..moveTo(p(0, 343).dx, p(0, 343).dy)
      ..quadraticBezierTo(p(135, 376).dx, p(135, 376).dy, p(270, 385).dx, p(270, 385).dy);
    canvas.drawPath(
      edge,
      Paint()
        ..color = highlight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _WavesPainter old) => old.background != background;
}
