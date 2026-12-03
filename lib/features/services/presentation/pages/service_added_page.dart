import '../../../../src.dart';

/// "Xizmat qo'shildi!" (dizayn E4.5): yashil belgi, qisqa ma'lumot kartasi,
/// maslahat va "Xizmatlarimga o'tish" / "Yana xizmat qo'shish".
class ServiceAddedPage extends StatelessWidget {
  final MasterServiceEntity service;

  const ServiceAddedPage({super.key, required this.service});

  void _toMyServices(BuildContext context) {
    final router = GoRouter.of(context);
    while (router.canPop()) {
      router.pop();
    }
    router.push(AppRoutes.myServices);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 40 + UstaAppBar.topInset(context), 16, 24),
        children: [
          Center(
            child: Container(
              width: 120,
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.c16A34A.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Container(
                width: 88,
                height: 88,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment(-0.9, -0.8),
                    end: Alignment(0.7, 0.5),
                    colors: [AppColors.c4ADE80, AppColors.c16A34A],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.c16A34A.withValues(alpha: 0.30),
                      blurRadius: 20,
                      spreadRadius: -4,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: AppSvgIcon(context.appSvgs.checkLine, size: 46, color: AppColors.cFFFFFF),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            s.serviceAddedTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 24,
              height: 29 / 24,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              s.serviceAddedText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: service.photoCount > 0
                      ? ServicePhotos.image(context, service, 0, width: 64, height: 64)
                      : CategoryImage(kind: service.kind, size: 64, radius: 14),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appTextTheme.titleSmall.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${s.money(service.price)} / ${s.priceUnit(service.unit)}',
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      service.active
                          ? StatusPill(label: s.activeShort, color: c.success)
                          : StatusPill(label: s.inactiveHidden, color: c.textSecondary),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: c.surfaceSecondary, borderRadius: BorderRadius.circular(14)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSvgIcon(context.appSvgs.lightbulb, size: 18, color: AppColors.cF59E0B),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.serviceTip,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 12,
                      height: 16.8 / 12,
                      fontWeight: FontWeight.w500,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          AppButton(
            label: s.goToMyServices,
            icon: context.appSvgs.briefcase,
            height: 48,
            expand: true,
            onPressed: () => _toMyServices(context),
          ),
          const SizedBox(height: 14),
          AppButton(
            label: s.addAnotherService,
            icon: context.appSvgs.plusLine,
            variant: AppButtonVariant.outline,
            height: 48,
            expand: true,
            onPressed: () => context.pushReplacement(AppRoutes.serviceForm),
          ),
        ],
      ),
    );
  }
}
