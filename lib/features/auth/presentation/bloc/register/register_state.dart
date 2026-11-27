part of 'register_bloc.dart';

class RegisterState extends Equatable {
  /// Joriy bosqich: 0 — shaxsiy ma'lumotlar, 1 — hudud, 2 — jadval, 3 — hujjatlar.
  final int step;
  final RegistrationEntity draft;
  final RequestStatus status;
  final String? error;

  const RegisterState({
    this.step = 0,
    this.draft = const RegistrationEntity(),
    this.status = RequestStatus.initial,
    this.error,
  });

  RegisterState copyWith({
    int? step,
    RegistrationEntity? draft,
    RequestStatus? status,
    String? error,
  }) {
    return RegisterState(
      step: step ?? this.step,
      draft: draft ?? this.draft,
      status: status ?? this.status,
      error: error,
    );
  }

  @override
  List<Object?> get props => [step, draft, status, error];
}
