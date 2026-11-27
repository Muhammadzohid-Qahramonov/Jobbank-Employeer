import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetProfileUseCase extends BaseUseCase<MasterProfileEntity, NoParams> {
  final ProfileRepository _repository;

  GetProfileUseCase(this._repository);

  @override
  Future<Either<Failure, MasterProfileEntity>> call(NoParams params) => _repository.getProfile();
}

@lazySingleton
class UpdateProfileUseCase extends BaseUseCase<MasterProfileEntity, MasterProfileEntity> {
  final ProfileRepository _repository;

  UpdateProfileUseCase(this._repository);

  @override
  Future<Either<Failure, MasterProfileEntity>> call(MasterProfileEntity profile) =>
      _repository.updateProfile(profile);
}
