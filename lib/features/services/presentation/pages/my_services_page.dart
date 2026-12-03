import '../../../../src.dart';

enum _ServicesFilter { all, active, inactive }

/// "Mening xizmatlarim" (dizayn E4.1).
class MyServicesPage extends StatefulWidget {
  const MyServicesPage({super.key});

  @override
  State<MyServicesPage> createState() => _MyServicesPageState();
}

class _MyServicesPageState extends State<MyServicesPage> {
  _ServicesFilter _filter = _ServicesFilter.all;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(
        title: Text(s.myServices),
        actions: [
          IconButton(
            tooltip: s.addService,
            icon: AppSvgIcon(context.appSvgs.plus),
            onPressed: () => context.push(AppRoutes.serviceForm),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<MyServicesBloc, MyServicesState>(
        builder: (context, state) {
          if (state.status == RequestStatus.loading && state.services.isEmpty) {
            return const BelowAppBar(child: Center(child: CircularProgressIndicator()));
          }
          if (state.status == RequestStatus.failure && state.services.isEmpty) {
            return AppRefresh.fill(
              onRefresh: () => _refreshServices(context),
              child: ErrorView(
                message: state.error ?? s.errorGeneric,
                onRetry: () => context.read<MyServicesBloc>().add(const MyServicesStarted()),
              ),
            );
          }
          final services = state.services.where((service) {
            return switch (_filter) {
              _ServicesFilter.all => true,
              _ServicesFilter.active => service.active,
              _ServicesFilter.inactive => !service.active,
            };
          }).toList();
          final labels = {
            _ServicesFilter.all: s.all,
            _ServicesFilter.active: s.activeFilter,
            _ServicesFilter.inactive: s.inactiveFilter,
          };

          return AppRefresh(
            onRefresh: () => _refreshServices(context),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 24),
              children: [
                InfoBanner(
                  text: s.servicesSummary(state.services.length, state.activeCount),
                  background: context.color.primaryLight,
                  style: context.appTextTheme.titleSmall.copyWith(
                    fontSize: 13,
                    color: context.color.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final entry in labels.entries)
                      AppChip(
                        label: entry.value,
                        selected: entry.key == _filter,
                        onTap: () => setState(() => _filter = entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (services.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: EmptyView(icon: context.appSvgs.category, title: s.noServices),
                  )
                else
                  for (final service in services) ...[
                    MyServiceCard(service: service),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomActionBar(
        child: AppButton(
          label: s.addNewService,
          icon: context.appSvgs.plus,
          expand: true,
          height: 52,
          onPressed: () => context.push(AppRoutes.serviceForm),
        ),
      ),
    );
  }
}

/// Pastga tortib yangilash — `GET /provider/services`.
Future<void> _refreshServices(BuildContext context) => RefreshSignal.run(
      (done) => context.read<MyServicesBloc>().add(MyServicesStarted(silent: true, done: done)),
    );
