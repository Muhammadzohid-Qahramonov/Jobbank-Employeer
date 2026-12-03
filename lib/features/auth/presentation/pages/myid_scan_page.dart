import 'dart:async';

import 'package:flutter/services.dart';

import '../../../../src.dart';

/// MyID — yuzni tekshirish (dizayn E1.4): qorong'i ekran, oval ramka,
/// tekshirish foizi. Tugagach `true` qaytaradi.
///
/// STATIK: kamera o'rniga namuna; foiz 0 → 100% gacha avtomatik o'sadi.
/// API: MyID SDK (`myid` paketi) chaqiriladi va natija backendga yuboriladi.
class MyIdScanPage extends StatefulWidget {
  const MyIdScanPage({super.key});

  static Future<bool> open(BuildContext context) async {
    final result = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute(fullscreenDialog: true, builder: (_) => const MyIdScanPage()),
    );
    return result ?? false;
  }

  @override
  State<MyIdScanPage> createState() => _MyIdScanPageState();
}

class _MyIdScanPageState extends State<MyIdScanPage> {
  Timer? _timer;
  int _percent = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 45), (t) {
      if (!mounted) return;
      if (_percent >= 100) {
        t.cancel();
        Future<void>.delayed(const Duration(milliseconds: 350), () {
          if (mounted) Navigator.of(context).pop(true);
        });
        return;
      }
      setState(() => _percent++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    const white = AppColors.cFFFFFF;
    // Dizayn (E1.4, 30-noyabr): yashil #16A34A (tungi #22C55E), ramka #2563EB.
    final dark = context.isDarkMode;
    final green = dark ? AppColors.c22C55E : AppColors.c16A34A;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF05070D),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    Material(
                      color: white.withValues(alpha: 0.12),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(context).pop(false),
                        child: SizedBox.square(
                          dimension: 40,
                          child: Center(child: AppSvgIcon(context.appSvgs.xMark, size: 20, color: white)),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const MyIdBadge(dark: true),
                    const Spacer(),
                    const SizedBox(width: 40),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  s.placeFaceInFrame,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 20,
                    height: 24 / 20,
                    fontWeight: FontWeight.w700,
                    color: white,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: 280,
                  height: 360,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 250,
                        height: 330,
                        decoration: const ShapeDecoration(
                          shape: OvalBorder(),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF334059), Color(0xFF141A29)],
                          ),
                        ),
                      ),
                      AppSvgIcon(context.appSvgs.userRound, size: 190, color: white.withValues(alpha: 0.22)),
                      CustomPaint(
                        size: const Size(270, 350),
                        painter: _FramePainter(
                          progress: _percent / 100,
                          guide: dark ? AppColors.c3B82F6 : AppColors.c2563EB,
                          done: green,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  s.holdPhoneHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
                  decoration: BoxDecoration(
                    color: white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: green, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        s.checkingPercent(_percent),
                        style: const TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Oval ramka: punktir (ko'k) va bajarilgan qism (yashil).
class _FramePainter extends CustomPainter {
  final double progress;
  final Color guide;
  final Color done;

  _FramePainter({required this.progress, required this.guide, required this.done});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    const start = -1.5707963267948966; // tepadan
    final dash = Paint()
      ..color = guide
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    // Punktir: 14 / 10 (taxminan) — ovalni teng bo'laklarga bo'lamiz.
    const segments = 46;
    const sweepAll = 6.283185307179586;
    for (var i = 0; i < segments; i++) {
      final a = start + sweepAll * i / segments;
      canvas.drawArc(rect, a, sweepAll / segments * 0.58, false, dash);
    }
    if (progress > 0) {
      canvas.drawArc(
        rect,
        start,
        sweepAll * progress,
        false,
        Paint()
          ..color = done
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FramePainter old) => old.progress != progress;
}

/// "🛡 MyID" belgisi (dizayn: `Badge/MyID`).
class MyIdBadge extends StatelessWidget {
  final bool dark;

  const MyIdBadge({super.key, this.dark = false});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: dark ? AppColors.cFFFFFF.withValues(alpha: 0.12) : c.surface,
        borderRadius: BorderRadius.circular(999),
        border: dark ? null : Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSvgIcon(context.appSvgs.shieldCheck, size: 16, color: dark ? const Color(0xFF4ADE80) : c.success),
          const SizedBox(width: 6),
          Text(
            'MyID',
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: dark ? 13 : 14,
              fontWeight: FontWeight.w700,
              color: dark ? AppColors.cFFFFFF : c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
