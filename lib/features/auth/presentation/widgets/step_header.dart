import '../../../../src.dart';

/// "1-qadam / 4 ........ Shaxsiy ma'lumotlar" va progress chizig'i (dizayn E1.3).
class StepHeader extends StatelessWidget {
  /// 1 dan boshlab.
  final int step;
  final int total;
  final String label;

  const StepHeader({super.key, required this.step, required this.total, required this.label});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              s.stepOf(step, total),
              style: context.appTextTheme.labelLarge.copyWith(fontSize: 13, color: c.primary),
            ),
            const Spacer(),
            Text(
              label,
              style: context.appTextTheme.caption.copyWith(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: step / total),
            duration: const Duration(milliseconds: 300),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: c.border,
              color: c.primary,
            ),
          ),
        ),
      ],
    );
  }
}
