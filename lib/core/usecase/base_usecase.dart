import '../../src2.dart';
import "../../src.dart";

abstract class BaseUseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Parametr talab qilmaydigan UseCase'lar uchun.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
