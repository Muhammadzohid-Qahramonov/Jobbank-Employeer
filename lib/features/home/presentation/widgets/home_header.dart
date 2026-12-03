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
        // Liquid Glass doira — mijoz ilovasidagi 🔔 bilan bir xil (sahifa
        // bilan birga aylanadi — blur'siz).
        PressEffect(
          scale: 0.94,
          child: GestureDetector(
            onTap: () => context.push(AppRoutes.notifications),
            // Belgi shisha doiradan tashqariga chiqadi — shisha (u kesadi)
            // alohida qatlamda.
            child: SizedBox.square(
                dimension: 46,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: GlassSurface(
                        circle: true,
                        tint: isDark ? null : AppColors.cFFFFFF,
                        opacity: isDark ? 0.55 : 0.45,
                        blur: 0,
                        shadow: false,
                        child: const SizedBox.expand(),
                      ),
                    ),
                    AppSvgIcon(context.appSvgs.bell, size: 22, color: c.textPrimary),
                    // Son doiraning yuqori-o'ng burchagidan tashqarida (markazi
                    // doira chegarasidan tashqarida) — ikonka ustiga tushmaydi.
                    if (unread > 0)
                      Positioned(
                        top: -7,
                        right: -7,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 20),
                          height: 20,
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.cDC2626,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isDark ? c.background : AppColors.cFFFFFF,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            unread > 9 ? '9+' : '$unread',
                            style: const TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 11,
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
        ),
      ],
    );
  }
}
