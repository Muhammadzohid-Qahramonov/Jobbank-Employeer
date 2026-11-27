import '../../../../src.dart';

/// Tanishtiruv sahifalari tepasidagi kichik "ilova bo'laklari"
/// (dizayn E0.5–E0.7 `Illustration`). 390×410 maydonga (Hero) chiziladi:
/// orqada ko'k doira va punktir halqa, ustida kartochkalar.
class OnboardingIllustration extends StatelessWidget {
  /// 0 — buyurtmalar, 1 — jadval va hudud, 2 — daromad.
  final int index;

  const OnboardingIllustration({super.key, required this.index});

  // Hero 104px dan boshlanadi — dizayndagi koordinatalar shunga suriladi.
  static const double _top = 104;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: 390,
        height: 410,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(left: 71, top: 139 - _top, child: _Blob()),
            const Positioned(left: 48, top: 115 - _top, child: _DashedRing()),
            ...switch (index) {
              0 => _orders(context),
              1 => _schedule(context),
              _ => _earnings(context),
            },
          ],
        ),
      ),
    );
  }

  List<Widget> _orders(BuildContext context) {
    final c = context.color;
    return [
      Positioned(
        left: 75,
        top: 156 - _top,
        child: _Card(
          width: 240,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: _t(context.s.newOrderShort, 9.3, FontWeight.w600, c.textSecondary)),
                  _Pill(
                    color: c.danger,
                    icon: context.appSvgs.timeCircle,
                    text: '${context.s.quickShort} · 00:47',
                  ),
                ],
              ),
              const SizedBox(height: 7.7),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9.3),
                    child: Image.asset(context.appPngs.catPlumbing, width: 34, height: 34, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 7.7),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _t("Unitaz o'rnatish", 11.6, FontWeight.w700, c.textPrimary),
                      const SizedBox(height: 1.5),
                      _t('Chilonzor · 2.4 km', 9.3, FontWeight.w500, c.textSecondary),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 7.7),
              Row(
                children: [
                  Expanded(child: _t(context.s.servicePrice, 9.3, FontWeight.w500, c.textSecondary)),
                  _t(context.s.money(100000), 12.4, FontWeight.w800, c.primary),
                ],
              ),
              const SizedBox(height: 7.7),
              Row(
                children: [
                  Container(
                    width: 77,
                    height: 31,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9.3),
                      border: Border.all(color: c.border, width: 0.77),
                    ),
                    child: _t(context.s.reject, 10, FontWeight.w600, c.textSecondary),
                  ),
                  const SizedBox(width: 6.2),
                  Expanded(
                    child: Container(
                      height: 31,
                      decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(9.3)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppSvgIcon(context.appSvgs.check, size: 12, color: AppColors.cFFFFFF),
                          const SizedBox(width: 4.6),
                          _t(context.s.accept, 10, FontWeight.w700, AppColors.cFFFFFF),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      Positioned(
        left: 191,
        top: 123 - _top,
        child: _Chip(
          icon: context.appSvgs.notification,
          iconColor: c.primary,
          text: context.s.newOrdersCountShort(3),
        ),
      ),
    ];
  }

  List<Widget> _schedule(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return [
      Positioned(
        left: 75,
        top: 140 - _top,
        child: _Card(
          width: 240,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _t(s.workDaysShort, 10, FontWeight.w700, c.textPrimary),
              const SizedBox(height: 9.3),
              Row(
                children: [
                  for (var d = 1; d <= 7; d++) ...[
                    if (d > 1) const SizedBox(width: 4.6),
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: d <= 5 ? c.primary : c.surfaceSecondary,
                        borderRadius: BorderRadius.circular(7.7),
                      ),
                      child: _t(s.weekdayShort(d), 9.3, FontWeight.w700, d <= 5 ? AppColors.cFFFFFF : c.hint),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 9.3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9.3, vertical: 6.2),
                decoration: BoxDecoration(color: c.surfaceSecondary, borderRadius: BorderRadius.circular(9.3)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppSvgIcon(context.appSvgs.timeCircle, size: 12, color: c.primary),
                    const SizedBox(width: 6.2),
                    _t('09:00 — 18:00', 10.8, FontWeight.w600, c.textPrimary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      Positioned(
        left: 91,
        top: 318 - _top,
        child: _Card(
          width: 228,
          radius: 15.5,
          padding: 10.8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _t('${s.workArea} · ${s.tashkentShort}', 9.3, FontWeight.w600, c.textSecondary),
              const SizedBox(height: 6.2),
              Row(
                children: [
                  _Pill(color: c.primary, icon: context.appSvgs.check, text: 'Chilonzor'),
                  const SizedBox(width: 4.6),
                  _Pill(color: c.primary, icon: context.appSvgs.check, text: 'Yunusobod'),
                  const SizedBox(width: 4.6),
                  _Pill(color: c.textSecondary, text: 'Olmazor'),
                ],
              ),
            ],
          ),
        ),
      ),
      Positioned(
        left: 247,
        top: 117 - _top,
        child: _Chip(
          leading: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: c.success, shape: BoxShape.circle),
          ),
          text: s.online,
          textColor: c.success,
          bold: true,
        ),
      ),
    ];
  }

  List<Widget> _earnings(BuildContext context) {
    final s = context.s;
    final c = context.color;
    const bars = [29.0, 48.0, 36.0, 62.0, 54.0, 74.0, 23.0];
    return [
      Positioned(
        left: 75,
        top: 148 - _top,
        child: _Card(
          width: 240,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: _t(s.thisWeek, 9.3, FontWeight.w600, c.textSecondary)),
                  _Pill(color: c.success, icon: context.appSvgs.graph, text: '+12%'),
                ],
              ),
              const SizedBox(height: 9.3),
              _t(s.money(1860000), 18.6, FontWeight.w800, c.textPrimary),
              const SizedBox(height: 9.3),
              SizedBox(
                height: 86,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < bars.length; i++) ...[
                      if (i > 0) const SizedBox(width: 7.7),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 22,
                            height: bars[i],
                            decoration: BoxDecoration(
                              color: i == 5 ? c.primary : c.primary.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(4.6),
                            ),
                          ),
                          const SizedBox(height: 3),
                          _t(s.weekdayShort(i + 1), 7.7, FontWeight.w500, c.hint),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      Positioned(
        left: 199,
        top: 120 - _top,
        child: _Chip(icon: context.appSvgs.starBold, iconColor: c.warning, text: '4.9 · ${s.reviewsCountShort(128)}', bold: true),
      ),
      Positioned(
        left: 81,
        top: 374 - _top,
        child: _Chip(icon: context.appSvgs.tickSquareBold, iconColor: c.success, text: s.jobsDoneCount(24)),
      ),
    ];
  }

  static Widget _t(String text, double size, FontWeight weight, Color color) => Text(
        text,
        maxLines: 1,
        style: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: size,
          height: 1.22,
          fontWeight: weight,
          color: color,
        ),
      );
}

class _Blob extends StatelessWidget {
  const _Blob();

  @override
  Widget build(BuildContext context) => Container(
        width: 248,
        height: 248,
        decoration: BoxDecoration(color: context.color.primary.withValues(alpha: 0.08), shape: BoxShape.circle),
      );
}

class _DashedRing extends StatelessWidget {
  const _DashedRing();

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: const Size(294, 294),
        painter: _DashedCirclePainter(context.color.primary.withValues(alpha: 0.10)),
      );
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;

  _DashedCirclePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.16;
    final radius = size.width / 2;
    final center = Offset(radius, radius);
    const dash = 4.64, gap = 6.19;
    final circumference = 2 * 3.141592653589793 * radius;
    final count = (circumference / (dash + gap)).floor();
    final sweep = dash / radius;
    for (var i = 0; i < count; i++) {
      final start = i * (dash + gap) / radius;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter old) => old.color != color;
}

/// Oq kartochka (radius 17, soya 0F1733 10%).
class _Card extends StatelessWidget {
  final double width;
  final double radius;
  final double padding;
  final Widget child;

  const _Card({required this.width, required this.child, this.radius = 17, this.padding = 12.4});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: context.color.surface,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F1733).withValues(alpha: 0.10),
            offset: const Offset(0, 7.7),
            blurRadius: 21.7,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Rangli 14% fonli kichik yorliq.
class _Pill extends StatelessWidget {
  final Color color;
  final String? icon;
  final String text;

  const _Pill({required this.color, required this.text, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.1),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(7.7)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppSvgIcon(icon!, size: 9, color: color),
            const SizedBox(width: 3.1),
          ],
          Text(
            text,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 8.5,
              height: 1.22,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartalar atrofidagi oq "suzuvchi" yorliq (radius 11).
class _Chip extends StatelessWidget {
  final String? icon;
  final Color? iconColor;
  final Widget? leading;
  final String text;
  final Color? textColor;
  final bool bold;

  const _Chip({required this.text, this.icon, this.iconColor, this.leading, this.textColor, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9.3, vertical: 6.2),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(10.8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F1733).withValues(alpha: 0.10),
            offset: const Offset(0, 7.7),
            blurRadius: 21.7,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) leading! else if (icon != null) AppSvgIcon(icon!, size: 12, color: iconColor ?? c.primary),
          SizedBox(width: leading != null ? 4.6 : 6.2),
          Text(
            text,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 9.3,
              height: 1.22,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: textColor ?? c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
