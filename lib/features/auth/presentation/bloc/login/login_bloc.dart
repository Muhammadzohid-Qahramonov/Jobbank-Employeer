import '../../../../../src.dart';

part 'login_event.dart';
part 'login_state.dart';

/// Kirish: SMS kod so'rash (E1.1) va tasdiqlash (E1.2).
@injectable
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final SendCodeUseCase _sendCode;
  final VerifyCodeUseCase _verifyCode;

  LoginBloc(this._sendCode, this._verifyCode) : super(const LoginState()) {
    on<LoginCodeRequested>(_onCodeRequested);
    on<LoginCodeSubmitted>(_onCodeSubmitted);
  }

  Future<void> _onCodeRequested(LoginCodeRequested event, Emitter<LoginState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading, phone: event.phone, step: LoginStep.phone));
    final result = await _sendCode(SendCodeParams(event.phone, register: event.register));
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (isNew) => emit(state.copyWith(status: RequestStatus.success, step: LoginStep.codeSent, isNewUser: isNew)),
    );
  }

  Future<void> _onCodeSubmitted(LoginCodeSubmitted event, Emitter<LoginState> emit) async {
    // Yangi foydalanuvchi: kod ro'yxatdan o'tishda (`POST /auth/register`)
    // tekshiriladi — alohida tekshirish endpointi yo'q.
    if (event.isNewUser) {
      emit(state.copyWith(status: RequestStatus.success, phone: event.phone, step: LoginStep.verified, isNewUser: true));
      return;
    }
    emit(state.copyWith(status: RequestStatus.loading, phone: event.phone, step: LoginStep.code));
    final result = await _verifyCode(VerifyCodeParams(phone: event.phone, code: event.code));
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (_) => emit(state.copyWith(status: RequestStatus.success, step: LoginStep.verified)),
    );
  }
}
