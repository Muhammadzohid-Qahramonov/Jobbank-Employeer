import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetThemeModeUseCase extends BaseUseCase<AppThemeMode, NoParams> {
  final SettingsRepository _repository;

  GetThemeModeUseCase(this._repository);

  @override
  Future<Either<Failure, AppThemeMode>> call(NoParams params) {
    return _repository.getThemeMode();
  }
}

@lazySingleton
class SaveThemeModeUseCase extends BaseUseCase<Unit, AppThemeMode> {
  final SettingsRepository _repository;

  SaveThemeModeUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(AppThemeMode params) {
    return _repository.saveThemeMode(params);
  }
}
