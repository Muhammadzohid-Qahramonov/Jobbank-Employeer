import '../../../../../src.dart';

part 'theme_event.dart';
part 'theme_state.dart';

/// Ko'rinish rejimi: tizim / yorug' / tungi. main.dart'da beriladi.
@injectable
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final GetThemeModeUseCase _getMode;
  final SaveThemeModeUseCase _saveMode;

  ThemeBloc(this._getMode, this._saveMode) : super(const ThemeState()) {
    on<ThemeStarted>(_onStarted);
    on<ThemeModeChanged>(_onChanged);
  }

  Future<void> _onStarted(ThemeStarted event, Emitter<ThemeState> emit) async {
    final result = await _getMode(const NoParams());
    result.fold((_) {}, (mode) => emit(ThemeState(mode: mode)));
  }

  Future<void> _onChanged(ThemeModeChanged event, Emitter<ThemeState> emit) async {
    emit(ThemeState(mode: event.mode));
    await _saveMode(event.mode);
  }
}
