import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetEarningsUseCase extends BaseUseCase<EarningsEntity, EarningsPeriod> {
  final EarningsRepository _repository;

  GetEarningsUseCase(this._repository);

  @override
  Future<Either<Failure, EarningsEntity>> call(EarningsPeriod period) =>
      _repository.getEarnings(period);
}
