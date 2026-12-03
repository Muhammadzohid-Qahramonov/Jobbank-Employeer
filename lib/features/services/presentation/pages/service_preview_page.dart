import '../../../../src.dart';

/// "Ko'rib chiqish" — xizmat mijozga qanday ko'rinishi (dizayn E4.4).
/// "E'lon qilish" xizmatni saqlaydi va uni oldingi sahifaga qaytaradi.
class ServicePreviewPage extends StatelessWidget {
  final MasterServiceEntity service;

  const ServicePreviewPage({super.key, required this.service});

  Future<void> _publish(BuildContext context) async {
    final bloc = context.read<MyServicesBloc>()..add(MyServiceSaved(service));
    final state = await bloc.stream.firstWhere((st) => st.saveStatus != RequestStatus.loading);
    if (!context.mounted) return;
    if (state.saveStatus == RequestStatus.success) {
      // Saqlangan xizmat (serverdagi ID va rasm bilan) ro'yxat boshida turadi.
      context.pop(state.services.isNotEmpty ? state.services.first : service);
    } else {
      AppToast.error(context, state.error ?? context.s.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final profile = context.watch<ProfileBloc>().state.profile;
    final region = Regions.bySlug(context.read<WorkSettingsBloc>().state.settings.regionSlug);
    final saving = context.select<MyServicesBloc, bool>(
      (b) => b.state.saveStatus == RequestStatus.loading,
    );
    final meta = TextStyle(
      fontFamily: AppTextStyles.fontFamily,
      fontSize: 12,
      height: 15 / 12,
      fontWeight: FontWeight.w500,
      color: c.textSecondary,
    );
    Widget metaItem(String icon, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSvgIcon(icon, size: 15, color: c.textSecondary),
            const SizedBox(width: 5),
            Text(text, style: meta),
          ],
        );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(title: Text(s.previewTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: c.primaryLight, borderRadius: BorderRadius.circular(14)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSvgIcon(context.appSvgs.eye, size: 18, color: c.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.previewInfo,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 12,
                      height: 16.8 / 12,
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: c.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (service.photoCount > 0) ServiceGallery(count: service.photoCount, height: 200, service: service),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CategoryTag(kind: service.kind),
                      const SizedBox(height: 12),
                      Text(
                        service.title,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 19,
                          height: 23 / 19,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ServicePriceLine(service: service),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        children: [
                          metaItem(context.appSvgs.clock, s.durationValue(service.durationMinutes)),
                          metaItem(context.appSvgs.mapPin, region.nameOf(context.lang)),
                          if (service.warrantyMonths != null)
                            metaItem(context.appSvgs.shieldCheck, s.warrantyMonthsLabel(service.warrantyMonths!)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(color: c.border, height: 1),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          GradientAvatar(name: profile.fullName, size: 40),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        profile.fullName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.appTextTheme.titleSmall,
                                      ),
                                    ),
                                    if (profile.verified) ...[
                                      const SizedBox(width: 5),
                                      AppSvgIcon(context.appSvgs.badgeCheck, size: 15, color: c.primary),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    AppSvgIcon(context.appSvgs.starLine, size: 13, color: AppColors.cF59E0B),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        s.masterStatsLine(profile.rating, profile.reviewsCount, profile.completedOrders),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: meta,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (service.description.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(s.descriptionLabel, style: context.appTextTheme.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        Text(
                          service.description,
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 13,
                            height: 18.9 / 13,
                            fontWeight: FontWeight.w500,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                      if (service.photoCount > 0) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (var i = 0; i < service.photoCount && i < 4; i++) ...[
                              if (i > 0) const SizedBox(width: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: ServicePhotos.image(context, service, i, width: 64, height: 64),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: TwoButtonsBar(
        left: AppButton(
          label: s.edit,
          icon: context.appSvgs.pencil,
          variant: AppButtonVariant.outline,
          height: 48,
          expand: true,
          onPressed: () => context.pop(),
        ),
        right: AppButton(
          label: s.publish,
          icon: context.appSvgs.sendLine,
          height: 48,
          expand: true,
          loading: saving,
          onPressed: () => _publish(context),
        ),
      ),
    );
  }
}
