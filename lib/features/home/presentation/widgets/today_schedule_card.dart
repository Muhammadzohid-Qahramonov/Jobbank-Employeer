import '../../../../src.dart';

/// "Bugungi jadval · 09:00 — 18:00 · 4 ta tuman ...... O'zgartirish"
/// (dizayn E2.2 `ScheduleCard`).
class TodayScheduleCard extends StatelessWidget {
  final String? schedule;
  final int districts;

  const TodayScheduleCard({super.key, required this.schedule, required this.districts});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final range = schedule;
    return HomeCard(
      onTap: () => context.push(AppRoutes.schedule),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: AppSvgIcon(context.appSvgs.calendarClock, size: 22, color: c.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.todayScheduleTitle, style: context.appTextTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  range == null ? s.dayOff : s.scheduleWithDistricts(range, districts),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appTextTheme.bodySmall.copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(s.change, style: context.appTextTheme.textNavigation.copyWith(fontSize: 13)),
        ],
      ),
    );
  }
}

/// "Faol buyurtmalar yo'q" bo'sh holati (dizayn E2.2 `EmptyState`).
class HomeEmptyCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const HomeEmptyCard({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return HomeCard(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 28),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.surfaceSecondary, shape: BoxShape.circle),
            child: AppSvgIcon(context.appSvgs.cloudOff, size: 32, color: c.hint),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 16,
              height: 20 / 16,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 13,
                height: 16 / 13,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
