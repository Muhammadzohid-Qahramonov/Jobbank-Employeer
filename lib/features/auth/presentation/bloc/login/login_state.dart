part of 'login_bloc.dart';

enum LoginStep {
  /// Raqam kiritilmoqda / kod so'ralmoqda.
  phone,

  /// SMS kod yuborildi.
  codeSent,

  /// Kod tekshirilmoqda.
  code,

  /// Kod to'g'ri — kirildi.
  verified,
}

class LoginState extends Equatable {
  final RequestStatus status;
  final LoginStep step;
  final String phone;

  /// Raqam ro'yxatdan o'tmagan — kod tasdiqlangach ro'yxatdan o'tish ochiladi.
  final bool isNewUser;

  /// Yangi foydalanuvchi uchun `register_token` (statik rejimda — SMS kod).
  final String registerToken;
  final String? error;

  const LoginState({
    this.status = RequestStatus.initial,
    this.step = LoginStep.phone,
    this.phone = '',
    this.isNewUser = false,
    this.registerToken = '',
    this.error,
  });

  LoginState copyWith({
    RequestStatus? status,
    LoginStep? step,
    String? phone,
    bool? isNewUser,
    String? registerToken,
    String? error,
  }) {
    return LoginState(
      status: status ?? this.status,
      step: step ?? this.step,
      phone: phone ?? this.phone,
      isNewUser: isNewUser ?? this.isNewUser,
      registerToken: registerToken ?? this.registerToken,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, step, phone, isNewUser, registerToken, error];
}
