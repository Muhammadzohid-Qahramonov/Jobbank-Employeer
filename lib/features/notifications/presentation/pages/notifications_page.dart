import '../../../../src.dart';

/// "Bildirishnomalar" (dizayn E8.3): Bugun / Kecha / oldinroq guruhlari.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.notifications),
        actions: [
          IconButton(
            tooltip: s.markRead,
            onPressed: () => context.read<NotificationsBloc>().add(const NotificationsMarkedRead()),
            icon: AppSvgIcon(context.appSvgs.checkCheck, size: 24, color: context.color.primary),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<NotificationsBloc, NotificationsState>(
        builder: (context, state) {
          if (state.status == RequestStatus.loading && state.items.isEmpty) {
            return const NotificationsSkeleton();
          }
          if (state.items.isEmpty) {
            return EmptyView(icon: context.appSvgs.notification, title: s.noNotifications);
          }
          final groups = <String, List<NotificationEntity>>{};
          for (final item in state.items) {
            groups.putIfAbsent(s.groupDay(item.date), () => []).add(item);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              for (final group in groups.entries) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FieldLabel(label: group.key),
                ),
                for (final item in group.value) ...[
                  NotificationTile(
                    item: item,
                    onTap: switch (item.type) {
                      NotificationType.quickOrder || NotificationType.newOrder when item.orderNumber != null =>
                        () => context.push(AppRoutes.quickRequestPath(item.orderNumber!)),
                      NotificationType.rating => () => context.push(AppRoutes.reviews),
                      NotificationType.report => () => context.go(AppRoutes.earnings),
                      NotificationType.schedule => () => context.push(AppRoutes.schedule),
                      _ => null,
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}
