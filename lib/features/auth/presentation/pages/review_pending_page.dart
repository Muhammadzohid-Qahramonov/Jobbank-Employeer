import '../../../../src.dart';

/// "Arizangiz tekshirilmoqda" (dizayn E1.8).
class ReviewPendingPage extends StatelessWidget {
  const ReviewPendingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final now = DateTime.now();
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: context.canPop() ? const UstaAppBar() : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 48),
                  child: Column(
                    children: [
                      Container(
                        width: 112,
                        height: 112,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.warning.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Container(
                          width: 76,
                          height: 76,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.warning.withValues(alpha: 0.25),
                            shape: BoxShape.circle,
                          ),
                          child: AppSvgIcon(context.appSvgs.timeCircle, size: 34, color: c.warning),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        s.applicationInReview,
                        textAlign: TextAlign.center,
                        style: context.appTextTheme.headlineLarge,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s.applicationInReviewHint,
                        textAlign: TextAlign.center,
                        style: context.appTextTheme.bodyMedium.copyWith(color: c.textSecondary),
                      ),
                      const SizedBox(height: 24),
                      AppCard(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Column(
                          children: [
                            _TimelineRow(
                              state: _StepState.done,
                              title: s.applicationSent,
                              subtitle: '${s.relativeDay(now)}, ${s.hm(now)}',
                            ),
                            _TimelineRow(
                              state: _StepState.current,
                              title: s.dataInReview,
                              subtitle: s.moderatorReviewing,
                            ),
                            _TimelineRow(
                              state: _StepState.pending,
                              title: s.profileActivates,
                              subtitle: s.startAcceptingOrders,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AppButton.tonal(
                label: s.supportService,
                icon: context.appSvgs.headset,
                expand: true,
                height: 52,
                onPressed: () => SupportSheet.show(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _StepState { done, current, pending }

class _TimelineRow extends StatelessWidget {
  final _StepState state;
  final String title;
  final String subtitle;

  const _TimelineRow({required this.state, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final Widget dot = switch (state) {
      _StepState.done => Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.success, shape: BoxShape.circle),
          child: AppSvgIcon(context.appSvgs.check, size: 14, color: AppColors.cFFFFFF),
        ),
      _StepState.current => Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.warning, shape: BoxShape.circle),
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: AppColors.cFFFFFF, shape: BoxShape.circle),
          ),
        ),
      _StepState.pending => Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.surfaceSecondary, shape: BoxShape.circle),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
          ),
        ),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          dot,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.appTextTheme.titleSmall.copyWith(
                    color: state == _StepState.pending ? c.textSecondary : c.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: context.appTextTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
