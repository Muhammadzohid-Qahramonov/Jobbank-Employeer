import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetMyServicesUseCase extends BaseUseCase<List<MasterServiceEntity>, NoParams> {
  final MyServicesRepository _repository;

  GetMyServicesUseCase(this._repository);

  @override
  Future<Either<Failure, List<MasterServiceEntity>>> call(NoParams params) =>
      _repository.getServices();
}

@lazySingleton
class SaveMyServiceUseCase extends BaseUseCase<MasterServiceEntity, MasterServiceEntity> {
  final MyServicesRepository _repository;

  SaveMyServiceUseCase(this._repository);

  @override
  Future<Either<Failure, MasterServiceEntity>> call(MasterServiceEntity service) =>
      _repository.save(service);
}

class SetServiceActiveParams extends Equatable {
  final String id;
  final bool active;

  const SetServiceActiveParams({required this.id, required this.active});

  @override
  List<Object?> get props => [id, active];
}

@lazySingleton
class SetServiceActiveUseCase extends BaseUseCase<MasterServiceEntity, SetServiceActiveParams> {
  final MyServicesRepository _repository;

  SetServiceActiveUseCase(this._repository);

  @override
  Future<Either<Failure, MasterServiceEntity>> call(SetServiceActiveParams params) =>
      _repository.setActive(params.id, params.active);
}

@lazySingleton
class DeleteMyServiceUseCase extends BaseUseCase<Unit, String> {
  final MyServicesRepository _repository;

  DeleteMyServiceUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(String id) => _repository.delete(id);
}
