import '../../../../src2.dart';
import '../../../../src.dart';

class SendCodeParams extends Equatable {
  final String phone;

  /// `true` — darhol ro'yxatdan o'tish kodini so'rash.
  final bool register;

  const SendCodeParams(this.phone, {this.register = false});

  @override
  List<Object?> get props => [phone, register];
}

/// SMS kod yuboradi. `Right(true)` — raqam yangi, ro'yxatdan o'tish kerak.
@lazySingleton
class SendCodeUseCase extends BaseUseCase<bool, SendCodeParams> {
  final AuthRepository _repository;

  SendCodeUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(SendCodeParams params) =>
      _repository.sendCode(params.phone, register: params.register);
}

class VerifyCodeParams extends Equatable {
  final String phone;
  final String code;
  final bool isNewUser;

  const VerifyCodeParams({required this.phone, required this.code, this.isNewUser = false});

  @override
  List<Object?> get props => [phone, code, isNewUser];
}

/// `Right('')` — kirildi; yangi foydalanuvchida `Right(register_token)`.
@lazySingleton
class VerifyCodeUseCase extends BaseUseCase<String, VerifyCodeParams> {
  final AuthRepository _repository;

  VerifyCodeUseCase(this._repository);

  @override
  Future<Either<Failure, String>> call(VerifyCodeParams params) =>
      _repository.verifyCode(params.phone, params.code, isNewUser: params.isNewUser);
}

@lazySingleton
class SubmitRegistrationUseCase extends BaseUseCase<Unit, RegistrationEntity> {
  final AuthRepository _repository;

  SubmitRegistrationUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(RegistrationEntity registration) =>
      _repository.submitRegistration(registration);
}
