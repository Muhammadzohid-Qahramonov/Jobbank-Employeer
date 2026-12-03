import '../../../../src.dart';

/// "Ish hududi" (dizayn E5.2).
class WorkAreaPage extends StatefulWidget {
  const WorkAreaPage({super.key});

  @override
  State<WorkAreaPage> createState() => _WorkAreaPageState();
}

class _WorkAreaPageState extends State<WorkAreaPage> {
  late WorkSettingsEntity _settings = context.read<WorkSettingsBloc>().state.settings;

  Future<void> _save() async {
    final s = context.s;
    if (_settings.districts.isEmpty) {
      AppToast.warning(context, s.chooseDistrict);
      return;
    }
    final bloc = context.read<WorkSettingsBloc>()..add(WorkSettingsSaved(_settings));
    final state = await bloc.stream.firstWhere((st) => st.saveStatus != RequestStatus.loading);
    if (!mounted) return;
    if (state.saveStatus == RequestStatus.success) {
      AppToast.success(context, s.areaSaved);
      context.pop();
    } else {
      AppToast.error(context, state.error ?? s.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final saving = context.select<WorkSettingsBloc, bool>(
      (b) => b.state.saveStatus == RequestStatus.loading,
    );
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(title: Text(s.workArea)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 24),
        children: [
          Text(
            s.workAreaHint,
            style: context.appTextTheme.bodyMedium.copyWith(color: context.color.textSecondary),
          ),
          const SizedBox(height: 16),
          RegionPickerField(
            regionSlug: _settings.regionSlug,
            onChanged: (slug) => setState(() => _settings = _settings.copyWith(regionSlug: slug)),
          ),
          const SizedBox(height: 20),
          DistrictsChecklist(
            selected: _settings.districts,
            onChanged: (list) => setState(() => _settings = _settings.copyWith(districts: list)),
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
