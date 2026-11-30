import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class ProfileRepository {
  Future<Either<Failure, MasterProfileEntity>> getProfile();

  Future<Either<Failure, MasterProfileEntity>> updateProfile(MasterProfileEntity profile);

  Future<Either<Failure, MasterProfileEntity>> uploadAvatar(String path);

  Future<Either<Failure, MasterProfileEntity>> deleteAvatar();
}
