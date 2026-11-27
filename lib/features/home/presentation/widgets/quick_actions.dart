import '../../../../src.dart';

/// "Tezkor amallar" — 4 ta plitka (dizayn E2.1 / E2.2 `QuickActions`).
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final svgs = context.appSvgs;
    return Row(
      children: [
        _QuickTile(
          icon: svgs.calendarClock,
          color: c.primary,
          label: s.workSchedule,
          onTap: () => context.push(AppRoutes.schedule),
        ),
        const SizedBox(width: 10),
        _QuickTile(
          icon: svgs.mapPin,
          color: AppColors.c16A34A,
          label: s.workArea,
          onTap: () => context.push(AppRoutes.workArea),
        ),
        const SizedBox(width: 10),
        _QuickTile(
          icon: svgs.briefcase,
          color: AppColors.cF59E0B,
          label: s.myServicesShort,
          onTap: () => context.push(AppRoutes.myServices),
        ),
        const SizedBox(width: 10),
        _QuickTile(
          icon: svgs.wallet,
          color: AppColors.c8B5CF6,
          label: s.earnings,
          onTap: () => context.go(AppRoutes.earnings),
        ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  final String icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final isDark = context.isDarkMode;
    return Expanded(
      child: HomeCard(
        radius: 20,
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 14),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.20 : 0.12),
                shape: BoxShape.circle,
              ),
              child: AppSvgIcon(icon, size: 22, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 11,
                height: 13 / 11,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
