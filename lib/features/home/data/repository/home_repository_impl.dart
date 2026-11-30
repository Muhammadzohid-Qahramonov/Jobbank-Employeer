import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: HomeRepository)
class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource _remote;

  HomeRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, DashboardEntity>> getDashboard() => safeCall(_remote.getDashboard);

  @override
  Future<Either<Failure, bool>> setOnline(bool online) =>
      safeCall(() => _remote.setOnline(online));

  @override
  Future<Either<Failure, Unit>> reportLocation() => safeCall(() async {
        await _remote.reportLocation();
        return unit;
      });
}
