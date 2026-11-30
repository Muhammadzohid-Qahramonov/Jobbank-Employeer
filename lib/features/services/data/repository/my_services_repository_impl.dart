import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: MyServicesRepository)
class MyServicesRepositoryImpl implements MyServicesRepository {
  final MyServicesRemoteDataSource _remote;

  MyServicesRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, List<MasterServiceEntity>>> getServices() =>
      safeCall(_remote.getServices);

  @override
  Future<Either<Failure, MasterServiceEntity>> save(MasterServiceEntity service) =>
      safeCall(() => _remote.save(service));

  @override
  Future<Either<Failure, MasterServiceEntity>> setActive(String id, bool active) =>
      safeCall(() => _remote.setActive(id, active));

  @override
  Future<Either<Failure, Unit>> delete(String id) => safeCall(() async {
        await _remote.delete(id);
        return unit;
      });

  @override
  Future<Either<Failure, List<ReviewEntity>>> getReviews(String id, {int limit = 2}) =>
      safeCall(() => _remote.getReviews(id, limit: limit));
}
