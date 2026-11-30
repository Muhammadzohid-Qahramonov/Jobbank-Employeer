import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetEarningsUseCase extends BaseUseCase<EarningsEntity, EarningsQuery> {
  final EarningsRepository _repository;

  GetEarningsUseCase(this._repository);

  @override
  Future<Either<Failure, EarningsEntity>> call(EarningsQuery query) => _repository.getEarnings(query);
}
