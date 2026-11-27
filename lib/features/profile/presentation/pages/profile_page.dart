import '../../../../src.dart';

/// Pastki menyudagi "Profil" (dizayn E8.1).
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _logout(BuildContext context) async {
    final s = context.s;
    // "Akkauntdan chiqasizmi?" (dizayn E9.7).
    final confirmed = await AppDialog.confirm(
      context,
      icon: context.appSvgs.logOut,
      tone: DialogTone.danger,
      title: s.logoutTitle,
      message: s.logoutConfirm,
      confirmLabel: s.logout,
      confirmIcon: context.appSvgs.logOut,
      confirmVariant: AppButtonVariant.dangerSolid,
    );
    if (!confirmed) return;
    await sl<AuthRepository>().logout();
    if (context.mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final isDark = context.isDarkMode;
    final svgs = context.appSvgs;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final profile = context.watch<ProfileBloc>().state.profile;
    final work = context.watch<WorkSettingsBloc>().state.settings;
    final themeMode = context.select<ThemeBloc, AppThemeMode>((b) => b.state.mode);
    final language = context.select<LanguageBloc, String>((b) => b.state.languageCode);
    const gap = SizedBox(height: 14);

    return Scaffold(
      backgroundColor: isDark ? c.background : AppColors.cEEF3FA,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 340,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [AppColors.c1E3A8A.withValues(alpha: 0.7), c.background.withValues(alpha: 0)]
                      : [const Color(0xFFC7DBFB), AppColors.cEEF3FA.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 24 + bottomInset),
              children: [
                _ProfileHeader(profile: profile),
                gap,
                _QuickCards(profile: profile),
                gap,
                const _MyServicesSection(),
                gap,
                ProfileMenuGroup(
                  children: [
                    ProfileMenuTile(
                      icon: svgs.userRoundPen,
                      title: s.personalInfo,
                      onTap: () => context.push(AppRoutes.editProfile),
                    ),
                    ProfileMenuTile(
                      icon: svgs.scanFace,
                      title: s.myIdTitle,
                      value: profile.verified ? s.verified : s.onReview,
                      valueColor: profile.verified ? AppColors.c16A34A : c.warning,
                      onTap: () => AppToast.success(context, s.verifiedByMyIdLocked),
                    ),
                    ProfileMenuTile(
                      icon: svgs.calendarClock,
                      title: s.workSchedule,
                      onTap: () => context.push(AppRoutes.schedule),
                    ),
                    ProfileMenuTile(
                      icon: svgs.mapPin,
                      title: s.workArea,
                      subtitle: Regions.bySlug(work.regionSlug).nameOf(context.lang),
                      onTap: () => context.push(AppRoutes.workArea),
                    ),
                    ProfileMenuTile(
                      icon: svgs.wallet,
                      title: s.earningsAndReport,
                      onTap: () => context.go(AppRoutes.earnings),
                    ),
                  ],
                ),
                gap,
                ProfileMenuGroup(
                  children: [
                    ProfileMenuTile(
                      icon: svgs.bell,
                      title: s.notifications,
                      onTap: () => context.push(AppRoutes.notifications),
                    ),
                    ProfileMenuTile(
                      icon: svgs.sunLine,
                      title: s.appearance,
                      value: ThemeSheet.labelOf(context, themeMode),
                      onTap: () => ThemeSheet.show(context),
                    ),
                    ProfileMenuTile(
                      icon: svgs.languages,
                      title: s.appLanguage,
                      value: LanguageSheet.fullLabelOf(language),
                      onTap: () => LanguageSheet.show(context),
                    ),
                  ],
                ),
                gap,
                ProfileMenuGroup(
                  children: [
                    ProfileMenuTile(
                      icon: svgs.usersLine,
                      title: s.aboutUs,
                      onTap: () => context.push(AppRoutes.about),
                    ),
                    ProfileMenuTile(
                      icon: svgs.fileText,
                      title: s.termsOfUse,
                      onTap: () => context.push(AppRoutes.terms),
                    ),
                    ProfileMenuTile(
                      icon: svgs.shieldCheck,
                      title: s.privacyPolicy,
                      onTap: () => context.push(AppRoutes.privacy),
                    ),
                    ProfileMenuTile(
                      icon: svgs.headsetLine,
                      title: s.support,
                      onTap: () => SupportSheet.show(context),
                    ),
                  ],
                ),
                gap,
                Material(
                  color: isDark ? c.danger.withValues(alpha: 0.14) : const Color(0xFFFDECEC),
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _logout(context),
                    child: SizedBox(
                      height: 52,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppSvgIcon(svgs.logOut, size: 20, color: c.danger),
                          const SizedBox(width: 8),
                          Text(
                            s.logout,
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: c.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                gap,
                Text(
                  s.appVersionFull(AppConstants.appVersion, AppConstants.appBuild),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: c.hint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Avatar, ism (›), mutaxassislik va "TASDIQLANGAN" belgisi.
class _ProfileHeader extends StatelessWidget {
  final MasterProfileEntity profile;

  const _ProfileHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(AppRoutes.editProfile),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.cFFFFFF,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1F4099).withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: GradientAvatar(name: profile.fullName, size: 58),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        profile.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 18,
                          height: 22 / 18,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    AppSvgIcon(context.appSvgs.chevronRight, size: 20, color: c.hint),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      profile.specialtiesLabel(context.lang),
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: c.textSecondary,
                      ),
                    ),
                    if (profile.verified)
                      Container(
                        padding: const EdgeInsets.fromLTRB(7, 3, 8, 3),
                        decoration: BoxDecoration(
                          color: AppColors.c16A34A.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppSvgIcon(context.appSvgs.badgeCheck, size: 12, color: c.success),
                            const SizedBox(width: 4),
                            Text(
                              s.verifiedUpper,
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 10,
                                height: 12 / 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: c.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Yakunlangan buyurtmalar 312" va "Reyting · 4.9 [Sharhlar ›]" kartalari.
class _QuickCards extends StatelessWidget {
  final MasterProfileEntity profile;

  const _QuickCards({required this.profile});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    const white = AppColors.cFFFFFF;
    return Row(
      children: [
        Expanded(
          child: _GradientCard(
            colors: const [AppColors.c3B82F6, AppColors.c1D4ED8],
            icon: context.appSvgs.clipboardCheck,
            onTap: () => context.go(AppRoutes.orders),
            title: s.completedOrdersTitle,
            bottom: Text(
              '${profile.completedOrders}',
              style: const TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 26,
                height: 31.7 / 26,
                fontWeight: FontWeight.w700,
                color: white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _GradientCard(
            colors: const [Color(0xFF4AA8F8), Color(0xFF93CDFC)],
            icon: context.appSvgs.starLine,
            onTap: () => context.push(AppRoutes.reviews),
            title: s.ratingWith(profile.rating),
            bottom: Container(
              padding: const EdgeInsets.fromLTRB(14, 7, 10, 7),
              decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(999)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.reviewsShort,
                    style: const TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(width: 4),
                  AppSvgIcon(context.appSvgs.chevronRight, size: 14, color: const Color(0xFF0F172A)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GradientCard extends StatelessWidget {
  final List<Color> colors;
  final String icon;
  final String title;
  final Widget bottom;
  final VoidCallback onTap;

  const _GradientCard({
    required this.colors,
    required this.icon,
    required this.title,
    required this.bottom,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const white = AppColors.cFFFFFF;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 96,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: const Alignment(-0.9, -0.8),
            end: const Alignment(0.7, 0.5),
            colors: colors,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A4DCC).withValues(alpha: 0.22),
              blurRadius: 18,
              spreadRadius: -6,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -22,
              bottom: -18,
              child: Opacity(
                opacity: 0.16,
                child: AppSvgIcon(icon, size: 88, color: white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: white.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: AppSvgIcon(icon, size: 16, color: white),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 13,
                              height: 16 / 13,
                              fontWeight: FontWeight.w600,
                              color: white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  bottom,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Mening xizmatlarim [5] ...... Barchasi ›" va gorizontal kartalar.
class _MyServicesSection extends StatelessWidget {
  const _MyServicesSection();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final services = context.select<MyServicesBloc, List<MasterServiceEntity>>((b) => b.state.services);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              s.myServices,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 16,
                height: 19.5 / 16,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: c.primaryLight, borderRadius: BorderRadius.circular(999)),
              child: Text(
                '${services.length}',
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: c.primary,
                ),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => context.push(AppRoutes.myServices),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(s.all, style: context.appTextTheme.textNavigation.copyWith(fontSize: 13)),
                  const SizedBox(width: 2),
                  AppSvgIcon(context.appSvgs.chevronRight, size: 16, color: c.primary),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 173,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              for (final service in services) ...[
                _ServiceMiniCard(service: service),
                const SizedBox(width: 10),
              ],
              const _AddServiceCard(),
            ],
          ),
        ),
      ],
    );
  }
}

class _ServiceMiniCard extends StatelessWidget {
  final MasterServiceEntity service;

  const _ServiceMiniCard({required this.service});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final active = service.active;
    return GestureDetector(
      onTap: () => context.push(AppRoutes.serviceDetailPath(service.id)),
      child: Container(
        width: 150,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 96,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(
                    opacity: active ? 1 : 0.55,
                    child: service.photoCount > 0
                        ? ServicePhotos.image(context, service, 0)
                        : ColoredBox(
                            color: c.primaryLight,
                            child: Center(child: CategoryImage(kind: service.kind, size: 56)),
                          ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: active ? AppColors.c16A34A : AppColors.c64748B,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(color: AppColors.cFFFFFF, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            active ? s.activeShort : s.hiddenShort,
                            style: const TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 10,
                              height: 12 / 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cFFFFFF,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 13,
                      height: 18 / 13,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.money(service.price),
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 13,
                      height: 16 / 13,
                      fontWeight: FontWeight.w700,
                      color: c.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      AppSvgIcon(context.appSvgs.starBold, size: 12, color: AppColors.cF59E0B),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          s.serviceRatingOrders(service.rating, service.ordersCount),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddServiceCard extends StatelessWidget {
  const _AddServiceCard();

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      onTap: () => context.push(AppRoutes.serviceForm),
      child: CustomPaint(
        painter: DashedBorderPainter(color: c.primary, radius: 18, strokeWidth: 1.5),
        child: Container(
          width: 110,
          decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(18)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.primaryLight, shape: BoxShape.circle),
                child: AppSvgIcon(context.appSvgs.plusLine, size: 20, color: c.primary),
              ),
              const SizedBox(height: 8),
              Text(
                context.s.addServiceTwoLine,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 12,
                  height: 14.6 / 12,
                  fontWeight: FontWeight.w600,
                  color: c.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
