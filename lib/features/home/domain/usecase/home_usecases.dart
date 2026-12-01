import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetDashboardUseCase extends BaseUseCase<DashboardEntity, NoParams> {
  final HomeRepository _repository;

  GetDashboardUseCase(this._repository);

  @override
  Future<Either<Failure, DashboardEntity>> call(NoParams params) => _repository.getDashboard();
}

@lazySingleton
class SetOnlineUseCase extends BaseUseCase<bool, bool> {
  final HomeRepository _repository;

  SetOnlineUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(bool online) => _repository.setOnline(online);
}

/// `POST /provider/location` — onlayn ustaning joylashuvi.
@lazySingleton
class ReportLocationUseCase extends BaseUseCase<Unit, NoParams> {
  final HomeRepository _repository;

  ReportLocationUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.reportLocation();
}
