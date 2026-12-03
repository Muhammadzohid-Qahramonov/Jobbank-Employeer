import '../../../../src.dart';

/// "Xizmat tafsiloti" (dizayn E4.6): galereya, ko'rinish kaliti, narx,
/// statistika, ma'lumotlar, tavsif, so'nggi sharhlar va "O'chirish" /
/// "Tahrirlash".
class ServiceDetailPage extends StatelessWidget {
  final String id;

  const ServiceDetailPage({super.key, required this.id});

  /// STATIK: xizmat bo'yicha so'nggi sharhlar (API rejimida —
  /// `GET /provider/services/{id}/reviews?per_page=2`).
  static List<ReviewEntity> _recentReviews(MasterServiceEntity service) {
    final now = DateTime.now();
    return [
      ReviewEntity(
        id: '${service.id}-r1',
        clientName: 'Sardor N.',
        serviceTitle: service.title,
        rating: 5,
        text: 'Juda tez va sifatli ishladi, rahmat!',
        date: now.subtract(const Duration(days: 15)),
      ),
      ReviewEntity(
        id: '${service.id}-r2',
        clientName: 'Dilnoza E.',
        serviceTitle: service.title,
        rating: 5,
        text: 'Vaqtida keldi, ishdan keyin tozalab ketdi.',
        date: DateTime(2026, 10, 12),
      ),
    ];
  }

  Future<void> _more(BuildContext context, MasterServiceEntity service) async {
    final s = context.s;
    final c = context.color;
    final action = await showAppSheet<String>(
      context,
      builder: (sheet) => AppSheetBody(
        title: service.title,
        children: [
          SheetActionTile(
            icon: sheet.appSvgs.pencil,
            title: s.edit,
            onTap: () => Navigator.of(sheet).pop('edit'),
          ),
          SheetActionTile(
            icon: service.active ? sheet.appSvgs.cloudOff : sheet.appSvgs.eye,
            color: c.warning,
            title: service.active ? s.inactiveHidden : s.activeVisible,
            onTap: () => Navigator.of(sheet).pop('toggle'),
          ),
          SheetActionTile(
            icon: sheet.appSvgs.trash,
            color: c.danger,
            titleColor: c.danger,
            title: s.deleteService,
            onTap: () => Navigator.of(sheet).pop('delete'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    switch (action) {
      case 'edit':
        context.push(AppRoutes.serviceForm, extra: service);
      case 'toggle':
        context.read<MyServicesBloc>().add(MyServiceToggled(service.id, !service.active));
      case 'delete':
        if (await confirmDeleteService(context, service) && context.mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final service = context.select<MyServicesBloc, MasterServiceEntity?>((b) {
      for (final item in b.state.services) {
        if (item.id == id) return item;
      }
      return null;
    });
    if (service == null) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: UstaAppBar(title: Text(s.serviceDetails)),
        body: BelowAppBar(child: EmptyView(icon: context.appSvgs.briefcase, title: s.noServices)),
      );
    }

    return Scaffold(
      // Galereya shisha panel ortidan boshlanadi (iOS 26 uslubi).
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(
        title: Text(s.serviceDetails),
        actions: [
          IconButton(
            onPressed: () => _more(context, service),
            icon: AppSvgIcon(context.appSvgs.ellipsisVertical, size: 22, color: c.textPrimary),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AppRefresh(
        onRefresh: () => RefreshSignal.run(
          (done) => context.read<MyServicesBloc>().add(MyServicesStarted(silent: true, done: done)),
        ),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (service.photoCount > 0 || StaticMode.enabled)
              ServiceGallery(
                count: service.photoCount < 1 ? 1 : service.photoCount,
                height: 230,
                initialIndex: service.photoCount > 1 ? 1 : 0,
                service: service,
              )
            else
              Container(
                height: 230,
                color: context.color.primaryLight,
                alignment: Alignment.center,
                child: CategoryImage(kind: service.kind, size: 96),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _VisibilityCard(service: service),
                  const SizedBox(height: 16),
                  CategoryTag(kind: service.kind),
                  const SizedBox(height: 8),
                  Text(
                    service.title,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 20,
                      height: 24 / 20,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ServicePriceLine(service: service),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _StatTile(
                        icon: context.appSvgs.eye,
                        color: c.primary,
                        value: formatNumber(service.views),
                        label: s.views,
                      ),
                      const SizedBox(width: 8),
                      _StatTile(
                        icon: context.appSvgs.clipboardCheck,
                        color: AppColors.c16A34A,
                        value: '${service.ordersCount}',
                        label: s.orders,
                      ),
                      const SizedBox(width: 8),
                      _StatTile(
                        icon: context.appSvgs.starLine,
                        color: AppColors.cF59E0B,
                        value: service.rating == 0 ? '—' : service.rating.toStringAsFixed(1),
                        label: s.rating,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _BorderedBox(
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: context.appSvgs.layoutGrid,
                          label: s.category,
                          value: service.kind.categoryOf(context.lang),
                        ),
                        Divider(color: c.border, height: 1),
                        _InfoRow(
                          icon: context.appSvgs.ruler,
                          label: s.priceUnitLabel,
                          value: s.priceUnitTitle(service.unit),
                        ),
                        Divider(color: c.border, height: 1),
                        _InfoRow(
                          icon: context.appSvgs.clock,
                          label: s.durationTitle,
                          value: s.durationValue(service.durationMinutes),
                        ),
                        if (service.createdAt != null) ...[
                          Divider(color: c.border, height: 1),
                          _InfoRow(
                            icon: context.appSvgs.calendarLine,
                            label: s.addedDate,
                            value: s.dateNumeric(service.createdAt!),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (service.description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _BorderedBox(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.descriptionLabel,
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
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
                      ),
                    ),
                  ],
                  _RecentReviews(
                    key: ValueKey('reviews-${service.id}'),
                    service: service,
                    staticReviews: StaticMode.enabled && service.ordersCount > 0 ? _recentReviews(service) : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: TwoButtonsBar(
        left: AppButton(
          label: s.delete,
          icon: context.appSvgs.trash,
          variant: AppButtonVariant.dangerSolid,
          height: 48,
          expand: true,
          onPressed: () async {
            if (await confirmDeleteService(context, service) && context.mounted) context.pop();
          },
        ),
        right: AppButton(
          label: s.edit,
          icon: context.appSvgs.pencil,
          height: 48,
          expand: true,
          onPressed: () => context.push(AppRoutes.serviceForm, extra: service),
        ),
      ),
    );
  }
}

class _VisibilityCard extends StatelessWidget {
  final MasterServiceEntity service;

  const _VisibilityCard({required this.service});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final active = service.active;
    final color = active ? AppColors.c16A34A : c.textSecondary;
    return _BorderedBox(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: AppSvgIcon(active ? context.appSvgs.eye : context.appSvgs.cloudOff, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  active ? s.activeVisible : s.inactiveHidden,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appTextTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  s.showToClientsHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appTextTheme.bodySmall.copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AppSwitch(
            value: active,
            onChanged: (v) => context.read<MyServicesBloc>().add(MyServiceToggled(service.id, v)),
          ),
        ],
      ),
    );
  }
}

/// Oq fon, 1px hoshiya, r18 blok.
class _BorderedBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _BorderedBox({required this.child, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: child,
    );
  }
}

class _StatTile extends StatelessWidget {
  final String icon;
  final Color color;
  final String value;
  final String label;

  const _StatTile({required this.icon, required this.color, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: AppSvgIcon(icon, size: 16, color: color),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 16,
                height: 20 / 16,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          AppSvgIcon(icon, size: 18, color: c.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewEntity review;
  final Color color;

  const _ReviewCard({required this.review, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return _BorderedBox(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Text(
                  InitialsAvatar.initialsOf(review.clientName),
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cFFFFFF,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.clientName,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    RatingStars(value: review.rating, size: 12, spacing: 2),
                  ],
                ),
              ),
              Text(
                context.s.orderTimeShort(review.date),
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: c.hint,
                ),
              ),
            ],
          ),
          if (review.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              review.text,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
          ],
          if (review.images.isNotEmpty) ...[
            const SizedBox(height: 10),
            ReviewImages(urls: review.images, size: 56),
          ],
        ],
      ),
    );
  }
}

/// "So'nggi sharhlar" bloki — sharh bo'lmasa ko'rinmaydi.
class _RecentReviews extends StatefulWidget {
  final MasterServiceEntity service;
  final List<ReviewEntity>? staticReviews;

  const _RecentReviews({super.key, required this.service, this.staticReviews});

  @override
  State<_RecentReviews> createState() => _RecentReviewsState();
}

class _RecentReviewsState extends State<_RecentReviews> {
  late final Future<List<ReviewEntity>> _future = _load();

  Future<List<ReviewEntity>> _load() async {
    final local = widget.staticReviews;
    if (local != null) return local;
    if (StaticMode.enabled) return const [];
    final result = await sl<MyServicesRepository>().getReviews(widget.service.id);
    return result.fold((_) => const [], (reviews) => reviews);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return FutureBuilder<List<ReviewEntity>>(
      future: _future,
      builder: (context, snapshot) {
        final reviews = snapshot.data ?? const <ReviewEntity>[];
        if (reviews.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.recentReviews,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => context.push(AppRoutes.reviews),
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
            for (final (i, review) in reviews.indexed) ...[
              const SizedBox(height: 16),
              _ReviewCard(
                review: review,
                // Dizayn (E4.6, 30-noyabr): ko'k avatar #2563EB (tungi #60A5FA).
                color: i.isEven
                    ? (context.isDarkMode ? const Color(0xFF60A5FA) : AppColors.c2563EB)
                    : AppColors.cFB923C,
              ),
            ],
          ],
        );
      },
    );
  }
}
