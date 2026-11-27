import '../../../../../src.dart';

part 'register_event.dart';
part 'register_state.dart';

/// Ro'yxatdan o'tish (4 bosqich, dizayn E1.3–E1.7).
@injectable
class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  static const int stepsCount = 4;

  final SubmitRegistrationUseCase _submit;

  RegisterBloc(this._submit) : super(const RegisterState()) {
    on<RegisterChanged>((event, emit) => emit(state.copyWith(draft: event.draft)));
    on<RegisterStepChanged>(
      (event, emit) => emit(state.copyWith(
        step: event.step < 0 ? 0 : (event.step >= stepsCount ? stepsCount - 1 : event.step),
      )),
    );
    on<RegisterSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(RegisterSubmitted event, Emitter<RegisterState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await _submit(state.draft);
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (_) => emit(state.copyWith(status: RequestStatus.success)),
    );
  }
}
