import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class EarningsRepository {
  /// Davr bo'yicha daromad hisoboti.
  Future<Either<Failure, EarningsEntity>> getEarnings(EarningsPeriod period);
}
