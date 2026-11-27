import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource _local;

  SettingsRepositoryImpl(this._local);

  @override
  Future<Either<Failure, String>> getLanguage() {
    return safeCall(() async => _local.getLanguage() ?? AppLocale.uz);
  }

  @override
  Future<Either<Failure, Unit>> saveLanguage(String code) {
    return safeCall(() async {
      await _local.saveLanguage(code);
      return unit;
    });
  }

  @override
  Future<Either<Failure, AppThemeMode>> getThemeMode() {
    return safeCall(() async => AppThemeMode.fromName(_local.getThemeMode()));
  }

  @override
  Future<Either<Failure, Unit>> saveThemeMode(AppThemeMode mode) {
    return safeCall(() async {
      await _local.saveThemeMode(mode.name);
      return unit;
    });
  }

}
