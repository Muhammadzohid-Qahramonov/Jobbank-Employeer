import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetWorkSettingsUseCase extends BaseUseCase<WorkSettingsEntity, NoParams> {
  final WorkRepository _repository;

  GetWorkSettingsUseCase(this._repository);

  @override
  Future<Either<Failure, WorkSettingsEntity>> call(NoParams params) => _repository.getSettings();
}

@lazySingleton
class SaveWorkSettingsUseCase extends BaseUseCase<WorkSettingsEntity, WorkSettingsEntity> {
  final WorkRepository _repository;

  SaveWorkSettingsUseCase(this._repository);

  @override
  Future<Either<Failure, WorkSettingsEntity>> call(WorkSettingsEntity settings) =>
      _repository.saveSettings(settings);
}
