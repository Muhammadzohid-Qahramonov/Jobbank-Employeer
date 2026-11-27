import '../../../../src.dart';

/// "Biz haqimizda" (dizayn E8.4): gradient sarlavha va ko'rsatkichlar,
/// missiya va 4 ta qadriyat kartasi.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final svgs = context.appSvgs;
    final values = s.aboutValues;
    final valueStyle = [
      (svgs.eye, c.primary),
      (svgs.lightning, AppColors.cF59E0B),
      (svgs.heartBold, AppColors.cEF4444),
      (svgs.graph, AppColors.c16A34A),
    ];
    // API: ko'rsatkichlar serverdan (umumiy statistika) olinadi.
    final stats = [
      ('1 200+', s.specialistsShort),
      ('15 000+', s.ordersShortLower),
      ('4.8', s.ratingLower),
    ];
    Widget valueCard(int i) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: valueStyle[i].$2.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AppSvgIcon(valueStyle[i].$1, size: 18, color: valueStyle[i].$2),
              ),
              const SizedBox(height: 8),
              Text(
                values[i].$1,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 14,
                  height: 18.9 / 14,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                values[i].$2,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 12,
                  height: 16.2 / 12,
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(s.aboutUs)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment(-1.2, -0.7),
                end: Alignment(0.4, 0.5),
                colors: [AppColors.c2563EB, Color(0xFF113399)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.cFFFFFF.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: AppSvgIcon(svgs.location, size: 18, color: AppColors.cFFFFFF),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Jobbank Usta',
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 22,
                        height: 28.6 / 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cFFFFFF,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  s.aboutHeroText,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 14,
                    height: 19.6 / 14,
                    color: AppColors.cFFFFFF,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (final (i, stat) in stats.indexed) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.cFFFFFF.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stat.$1,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontFamily: AppTextStyles.fontFamily,
                                  fontSize: 16,
                                  height: 21.6 / 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.cFFFFFF,
                                ),
                              ),
                              Text(
                                stat.$2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: AppTextStyles.fontFamily,
                                  fontSize: 11,
                                  height: 14.3 / 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.cFFFFFF,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.ourMission,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 16,
                    height: 21.6 / 16,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.ourMissionText,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    height: 16.2 / 12,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (var row = 0; row < 2; row++) ...[
            if (row > 0) const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: valueCard(row * 2)),
                  const SizedBox(width: 10),
                  Expanded(child: valueCard(row * 2 + 1)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
