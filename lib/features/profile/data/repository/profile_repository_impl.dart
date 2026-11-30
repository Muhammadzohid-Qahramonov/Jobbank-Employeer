import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: ProfileRepository)
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _remote;

  ProfileRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, MasterProfileEntity>> getProfile() => safeCall(_remote.getProfile);

  @override
  Future<Either<Failure, MasterProfileEntity>> updateProfile(MasterProfileEntity profile) =>
      safeCall(() => _remote.updateProfile(profile));

  @override
  Future<Either<Failure, MasterProfileEntity>> uploadAvatar(String path) =>
      safeCall(() => _remote.uploadAvatar(path));

  @override
  Future<Either<Failure, MasterProfileEntity>> deleteAvatar() => safeCall(_remote.deleteAvatar);
}
