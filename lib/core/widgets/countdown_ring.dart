import 'dart:async';

import '../../src.dart';

/// Tezkor buyurtma uchun aylana taymer (dizayn: qizil yoy + markazda soniyalar).
/// [seconds] dan 0 gacha har soniyada kamayadi.
class CountdownRing extends StatefulWidget {
  final int seconds;
  final int total;
  final double size;
  final double strokeWidth;
  final double fontSize;
  final Color? color;

  /// Har soniyada qolgan vaqt (masalan "00:47" yozuvi uchun).
  final ValueChanged<int>? onTick;

  /// Vaqt tugaganda bir marta chaqiriladi (dizayn E9.3 — "Vaqt tugadi").
  final VoidCallback? onFinished;

  const CountdownRing({
    super.key,
    required this.seconds,
    this.total = AppConstants.quickOrderSeconds,
    this.size = 44,
    this.strokeWidth = 3,
    this.fontSize = 12,
    this.color,
    this.onTick,
    this.onFinished,
  });

  @override
  State<CountdownRing> createState() => _CountdownRingState();
}

class _CountdownRingState extends State<CountdownRing> {
  Timer? _timer;
  late int _left = widget.seconds;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_left <= 0) {
        timer.cancel();
        return;
      }
      setState(() => _left--);
      widget.onTick?.call(_left);
      if (_left <= 0) {
        timer.cancel();
        widget.onFinished?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.color.danger;
    return SizedBox.square(
      dimension: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.square(
            dimension: widget.size,
            child: CircularProgressIndicator(
              value: widget.total == 0 ? 0 : _left / widget.total,
              strokeWidth: widget.strokeWidth,
              strokeCap: StrokeCap.round,
              color: color,
              backgroundColor: context.color.border,
            ),
          ),
          Text(
            '$_left',
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
