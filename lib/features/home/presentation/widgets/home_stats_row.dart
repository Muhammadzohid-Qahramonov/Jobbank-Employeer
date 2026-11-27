import '../../../../src.dart';

/// 3 ta ko'rsatkich: bugungi daromad, bugungi ishlar, reyting (dizayn E2.1).
class HomeStatsRow extends StatelessWidget {
  final DashboardEntity dashboard;

  const HomeStatsRow({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: StatTile(
              icon: context.appSvgs.graph,
              color: c.success,
              value: formatNumber(dashboard.todayEarnings),
              label: s.todayEarnings,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: StatTile(
              icon: context.appSvgs.document,
              color: c.primary,
              value: s.pieces(dashboard.todayJobs),
              label: s.todayJobs,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: StatTile(
              icon: context.appSvgs.starBold,
              color: c.warning,
              value: dashboard.rating.toStringAsFixed(1),
              label: s.rating,
            ),
          ),
        ],
      ),
    );
  }
}

/// Ikonka, qiymat va izohli kichik karta.
class StatTile extends StatelessWidget {
  final String icon;
  final Color color;
  final String value;
  final String label;

  const StatTile({
    super.key,
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TintedIconBox(icon: icon, color: color, size: 32, radius: 9, iconSize: 18),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: context.appTextTheme.titleMedium.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: context.appTextTheme.labelSmall.copyWith(height: 14 / 11),
          ),
        ],
      ),
    );
  }
}
