import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: EarningsRepository)
class EarningsRepositoryImpl implements EarningsRepository {
  final EarningsRemoteDataSource _remote;

  EarningsRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, EarningsEntity>> getEarnings(EarningsQuery query) =>
      safeCall(() => _remote.getEarnings(query));
}
