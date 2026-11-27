import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class AuthRepository {
  /// `Right(true)` — raqam yangi (ro'yxatdan o'tish kodi yuborildi).
  Future<Either<Failure, bool>> sendCode(String phone, {bool register = false});

  Future<Either<Failure, Unit>> verifyCode(String phone, String code);

  Future<Either<Failure, Unit>> submitRegistration(RegistrationEntity registration);

  Future<Either<Failure, Unit>> logout();

  /// Saqlangan sessiya (token) bormi.
  Future<bool> hasSession();
}
