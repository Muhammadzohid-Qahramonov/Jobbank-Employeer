import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;

  AuthRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, bool>> sendCode(String phone, {bool register = false}) =>
      safeCall(() => _remote.sendCode(phone, register: register));

  @override
  Future<Either<Failure, Unit>> verifyCode(String phone, String code) => safeCall(() async {
        await _remote.verifyCode(phone, code);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> submitRegistration(RegistrationEntity registration) =>
      safeCall(() async {
        await _remote.submitRegistration(registration);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> logout() => safeCall(() async {
        await _remote.logout();
        return unit;
      });

  @override
  Future<bool> hasSession() async {
    try {
      return await _remote.hasSession();
    } catch (_) {
      return false;
    }
  }
}
