import '../../../../src.dart';

/// Xizmat kartasi (dizayn E4.1): narx birligi bilan, yoqish/o'chirish va
/// "Tahrirlash".
class MyServiceCard extends StatelessWidget {
  final MasterServiceEntity service;

  const MyServiceCard({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final active = service.active;
    return AppCard(
      radius: 20,
      onTap: () => context.push(AppRoutes.serviceDetailPath(service.id)),
      onLongPress: () => confirmDeleteService(context, service),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ServiceIconBox(kind: service.kind, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.title,
                      style: context.appTextTheme.titleMedium.copyWith(
                        fontSize: 15,
                        color: active ? c.textPrimary : c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      service.kind.categoryOf(context.lang),
                      style: context.appTextTheme.bodySmall.copyWith(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: s.money(service.price),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(
                            text: ' / ${s.priceUnit(service.unit)}',
                            style: TextStyle(color: c.textSecondary),
                          ),
                        ],
                      ),
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 14,
                        color: active ? c.primary : c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              AppSwitch(
                value: active,
                onChanged: (v) => context.read<MyServicesBloc>().add(MyServiceToggled(service.id, v)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: c.border, height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: active
                    ? IconTextRow(
                        icon: context.appSvgs.timeCircle,
                        text: s.durationLine(service.durationMinutes),
                        style: context.appTextTheme.caption.copyWith(fontWeight: FontWeight.w500),
                      )
                    : Align(
                        alignment: Alignment.centerLeft,
                        child: StatusPill(
                          label: s.inactiveHidden,
                          color: c.textSecondary,
                          background: c.surfaceSecondary,
                        ),
                      ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => context.push(AppRoutes.serviceForm, extra: service),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppSvgIcon(context.appSvgs.edit, size: 18, color: c.primary),
                      const SizedBox(width: 6),
                      Text(s.edit, style: context.appTextTheme.textNavigation.copyWith(fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Xizmatni o'chirasizmi?" (dizayn E9.6) → xizmatni o'chiradi.
/// `true` — o'chirildi.
Future<bool> confirmDeleteService(BuildContext context, MasterServiceEntity service) async {
  final s = context.s;
  final bloc = context.read<MyServicesBloc>();
  final confirmed = await AppDialog.confirm(
    context,
    icon: context.appSvgs.delete,
    tone: DialogTone.danger,
    title: s.deleteServiceTitle,
    message: s.deleteServiceText(service.title),
    confirmLabel: s.delete,
    confirmIcon: context.appSvgs.delete,
    confirmVariant: AppButtonVariant.dangerSolid,
  );
  if (!confirmed) return false;
  bloc.add(MyServiceDeleted(service.id));
  if (context.mounted) AppToast.success(context, s.serviceDeleted);
  return true;
}
