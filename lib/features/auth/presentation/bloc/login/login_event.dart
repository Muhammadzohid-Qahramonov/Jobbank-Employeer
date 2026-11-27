part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

/// "Kod olish" yoki "Kodni qayta yuborish".
class LoginCodeRequested extends LoginEvent {
  final String phone;

  /// `true` — "Ro'yxatdan o'tish" havolasidan (ro'yxatdan o'tish kodi).
  final bool register;

  const LoginCodeRequested(this.phone, {this.register = false});

  @override
  List<Object?> get props => [phone, register];
}

class LoginCodeSubmitted extends LoginEvent {
  final String phone;
  final String code;
  final bool isNewUser;

  const LoginCodeSubmitted(this.phone, this.code, {this.isNewUser = false});

  @override
  List<Object?> get props => [phone, code, isNewUser];
}
