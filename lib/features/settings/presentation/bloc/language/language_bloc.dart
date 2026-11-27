import '../../../../../src.dart';

part 'language_event.dart';
part 'language_state.dart';

/// Ilova tili. main.dart'da beriladi; o'zgarganda [AppLocaleScope]
/// orqali barcha ekranlar yangi tilda qayta chiziladi.
@injectable
class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {
  static const List<String> supported = [
    AppLocale.uz,
    AppLocale.uzCyrl,
    AppLocale.ru,
    AppLocale.en,
  ];

  final GetSavedLanguageUseCase _getSaved;
  final SaveLanguageUseCase _save;

  LanguageBloc(this._getSaved, this._save) : super(const LanguageState()) {
    on<LanguageStarted>(_onStarted);
    on<LanguageChanged>(_onChanged);
  }

  Future<void> _onStarted(LanguageStarted event, Emitter<LanguageState> emit) async {
    final result = await _getSaved(const NoParams());
    final code = result.fold((_) => AppLocale.uz, (c) => c);
    _apply(supported.contains(code) ? code : AppLocale.uz, emit);
  }

  Future<void> _onChanged(LanguageChanged event, Emitter<LanguageState> emit) async {
    if (!supported.contains(event.languageCode)) return;
    _apply(event.languageCode, emit);
    await _save(event.languageCode);
  }

  void _apply(String code, Emitter<LanguageState> emit) {
    AppLocale.current = code;
    emit(LanguageState(languageCode: code));
  }
}
