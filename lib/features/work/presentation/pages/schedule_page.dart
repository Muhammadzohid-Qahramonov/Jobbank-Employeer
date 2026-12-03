import '../../../../src.dart';

/// "Ish jadvali" (dizayn E5.1).
class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late WorkSettingsEntity _settings = context.read<WorkSettingsBloc>().state.settings;

  Future<void> _save() async {
    final bloc = context.read<WorkSettingsBloc>()..add(WorkSettingsSaved(_settings));
    final state = await bloc.stream.firstWhere((st) => st.saveStatus != RequestStatus.loading);
    if (!mounted) return;
    final s = context.s;
    if (state.saveStatus == RequestStatus.success) {
      AppToast.success(context, s.scheduleSaved);
      context.pop();
    } else {
      AppToast.error(context, state.error ?? s.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final saving = context.select<WorkSettingsBloc, bool>(
      (b) => b.state.saveStatus == RequestStatus.loading,
    );
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(title: Text(s.workSchedule)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 24),
        children: [
          _ToggleCard(
            icon: context.appSvgs.lightning,
            color: c.success,
            title: s.autoOnline,
            subtitle: s.autoOnlineHint,
            value: _settings.autoOnline,
            onChanged: (v) => setState(() => _settings = _settings.copyWith(autoOnline: v)),
          ),
          const SizedBox(height: 18),
          Text(s.workDaysAndHours, style: context.appTextTheme.titleMedium.copyWith(fontSize: 15)),
          const SizedBox(height: 12),
          ScheduleDaysCard(
            days: _settings.days,
            onChanged: (days) => setState(() => _settings = _settings.copyWith(days: days)),
          ),
          const SizedBox(height: 12),
          _ToggleCard(
            icon: context.appSvgs.timeCircle,
            color: c.warning,
            title: s.lunchBreak,
            subtitle: s.lunchBreakHint('${_settings.lunchFrom} — ${_settings.lunchTo}'),
            value: _settings.lunchBreak,
            onChanged: (v) => setState(() => _settings = _settings.copyWith(lunchBreak: v)),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: AppButton(
          label: s.save,
          icon: context.appSvgs.check,
          expand: true,
          height: 52,
          loading: saving,
          onPressed: _save,
        ),
      ),
    );
  }
}

class _ToggleCard extends StatelessWidget {
  final String icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          TintedIconBox(icon: icon, color: color, size: 44, radius: 12, iconSize: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.appTextTheme.titleMedium.copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(subtitle, style: context.appTextTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 10),
          AppSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
