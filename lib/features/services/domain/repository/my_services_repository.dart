import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class MyServicesRepository {
  Future<Either<Failure, List<MasterServiceEntity>>> getServices();

  Future<Either<Failure, MasterServiceEntity>> save(MasterServiceEntity service);

  /// Xizmatni mijozlarga ko'rsatish / yashirish.
  Future<Either<Failure, MasterServiceEntity>> setActive(String id, bool active);

  /// Xizmatni butunlay o'chirish.
  Future<Either<Failure, Unit>> delete(String id);
}
