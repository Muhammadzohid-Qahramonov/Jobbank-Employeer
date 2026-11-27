part of 'register_bloc.dart';

sealed class RegisterEvent extends Equatable {
  const RegisterEvent();

  @override
  List<Object?> get props => [];
}

/// Ariza ma'lumotlari o'zgardi.
class RegisterChanged extends RegisterEvent {
  final RegistrationEntity draft;

  const RegisterChanged(this.draft);

  @override
  List<Object?> get props => [draft];
}

/// Bosqichga o'tish (0..3).
class RegisterStepChanged extends RegisterEvent {
  final int step;

  const RegisterStepChanged(this.step);

  @override
  List<Object?> get props => [step];
}

/// "Tekshiruvga yuborish".
class RegisterSubmitted extends RegisterEvent {
  const RegisterSubmitted();
}
