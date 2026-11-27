import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: WorkRepository)
class WorkRepositoryImpl implements WorkRepository {
  final WorkRemoteDataSource _remote;

  WorkRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, WorkSettingsEntity>> getSettings() => safeCall(_remote.getSettings);

  @override
  Future<Either<Failure, WorkSettingsEntity>> saveSettings(WorkSettingsEntity settings) =>
      safeCall(() => _remote.saveSettings(settings));
}
