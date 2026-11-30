import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class HomeRepository {
  /// Bugungi ko'rsatkichlar va onlayn holat.
  Future<Either<Failure, DashboardEntity>> getDashboard();

  /// Onlayn / oflayn rejimni o'zgartirish.
  Future<Either<Failure, bool>> setOnline(bool online);

  /// Usta joylashuvini serverga yuborish (onlayn paytda).
  Future<Either<Failure, Unit>> reportLocation();
}
