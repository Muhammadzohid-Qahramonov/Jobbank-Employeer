import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class WorkRepository {
  /// Ish jadvali va hududi.
  Future<Either<Failure, WorkSettingsEntity>> getSettings();

  Future<Either<Failure, WorkSettingsEntity>> saveSettings(WorkSettingsEntity settings);
}
