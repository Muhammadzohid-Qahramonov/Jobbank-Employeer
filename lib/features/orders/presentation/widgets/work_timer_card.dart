import 'dart:async';

import '../../../../src.dart';

/// "Ish vaqti 01:05:42" — gradientli taymer kartasi (dizayn E3.4).
class WorkTimerCard extends StatefulWidget {
  final DateTime startedAt;

  const WorkTimerCard({super.key, required this.startedAt});

  @override
  State<WorkTimerCard> createState() => _WorkTimerCardState();
}

class _WorkTimerCardState extends State<WorkTimerCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Vaqt `startedAt` dan hisoblanadi — ko'rinmaydigan paytda (ustida boshqa
    // sahifa) qayta qurish shart emas; ko'ringach darhol to'g'ri qiymat.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && TickerMode.getNotifier(context).value) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    TickerMode.of(context); // ko'rinadigan bo'lganda qayta quriladi
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final elapsed = DateTime.now().difference(widget.startedAt);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        gradient: AppGradients.brand(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppGradients.brandShadow(),
      ),
      child: Column(
        children: [
          Text(
            s.workTime,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.cFFFFFF.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            s.hhmmss(elapsed),
            style: const TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 36,
              height: 44 / 36,
              fontWeight: FontWeight.w700,
              color: AppColors.cFFFFFF,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            s.workStartedAtShort(s.hm(widget.startedAt)),
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.cFFFFFF.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
