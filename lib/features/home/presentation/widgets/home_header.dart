import '../../../../src.dart';

/// Bosh sahifa sarlavhasi (dizayn E2.1): gradient avatar, "Xayrli tong,"
/// salomi, ism va bildirishnomalar tugmasi (qizil son bilan).
class HomeHeader extends StatelessWidget {
  final MasterProfileEntity profile;

  const HomeHeader({super.key, required this.profile});

  String _greeting(AppStrings s) {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return s.goodMorning;
    if (hour >= 12 && hour < 18) return s.goodAfternoon;
    return s.goodEvening;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final isDark = context.isDarkMode;
    final unread = context.select<NotificationsBloc, int>((b) => b.state.unreadCount);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? AppColors.cFFFFFF.withValues(alpha: 0.2) : AppColors.cFFFFFF,
          ),
          child: GradientAvatar(name: profile.fullName, size: 43, imageUrl: profile.avatarUrl),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(s),
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 13,
                  height: 16 / 13,
                  fontWeight: FontWeight.w500,
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                profile.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 19,
                  height: 23 / 19,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => context.push(AppRoutes.notifications),
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: isDark ? c.surface : AppColors.cFFFFFF,
              shape: BoxShape.circle,
              border: isDark ? Border.all(color: c.border) : null,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F1F4D).withValues(alpha: isDark ? 0.3 : 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AppSvgIcon(context.appSvgs.bell, size: 22, color: c.textPrimary),
                if (unread > 0)
                  Positioned(
                    top: -3,
                    right: -3,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18),
                      height: 18,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.cDC2626,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: isDark ? c.background : AppColors.cFFFFFF,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        unread > 9 ? '9+' : '$unread',
                        style: const TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 10,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cFFFFFF,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
