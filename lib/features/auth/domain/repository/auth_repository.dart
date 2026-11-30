import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class AuthRepository {
  /// `Right(true)` — raqam yangi (ro'yxatdan o'tish kodi yuborildi).
  Future<Either<Failure, bool>> sendCode(String phone, {bool register = false});

  /// Kirish: tokenni saqlaydi (`Right('')`). Yangi foydalanuvchi:
  /// `Right(register_token)`.
  Future<Either<Failure, String>> verifyCode(String phone, String code, {bool isNewUser = false});

  Future<Either<Failure, Unit>> submitRegistration(RegistrationEntity registration);

  Future<Either<Failure, Unit>> logout();

  /// Saqlangan sessiya (token) bormi.
  Future<bool> hasSession();

  Future<Either<Failure, Unit>> sendDeleteAccountCode();

  Future<Either<Failure, Unit>> deleteAccount(String code);
}
