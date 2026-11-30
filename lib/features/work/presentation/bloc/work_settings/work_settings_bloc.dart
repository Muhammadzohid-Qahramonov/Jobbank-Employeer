import '../../../../../src.dart';

part 'work_settings_event.dart';
part 'work_settings_state.dart';

/// Ish jadvali va hududi — ilova darajasida (bosh sahifa, profil, jadval va
/// hudud sahifalari).
@injectable
class WorkSettingsBloc extends Bloc<WorkSettingsEvent, WorkSettingsState> {
  final GetWorkSettingsUseCase _get;
  final SaveWorkSettingsUseCase _save;

  WorkSettingsBloc(this._get, this._save) : super(const WorkSettingsState()) {
    on<WorkSettingsStarted>(_onStarted);
    on<WorkSettingsSaved>(_onSaved);
  }

  Future<void> _onStarted(WorkSettingsStarted event, Emitter<WorkSettingsState> emit) async {
    if (!event.silent) emit(state.copyWith(status: RequestStatus.loading));
    final result = await _get(const NoParams());
    result.fold(
      (failure) {
        // Fon yangilanishida xato bo'lsa — eski ma'lumot ko'rinib turadi.
        if (event.silent && state.status == RequestStatus.success) return;
        emit(state.copyWith(status: RequestStatus.failure, error: failure.message));
      },
      (settings) => emit(state.copyWith(status: RequestStatus.success, settings: settings)),
    );
    event.done?.complete();
  }


  Future<void> _onSaved(WorkSettingsSaved event, Emitter<WorkSettingsState> emit) async {
    emit(state.copyWith(saveStatus: RequestStatus.loading));
    final result = await _save(event.settings);
    result.fold(
      (failure) => emit(state.copyWith(saveStatus: RequestStatus.failure, error: failure.message)),
      (settings) => emit(state.copyWith(saveStatus: RequestStatus.success, settings: settings)),
    );
  }
}
