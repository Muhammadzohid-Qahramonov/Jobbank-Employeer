import '../../src2.dart';
import '../../src.dart';

/// Repository'larda data source chaqiruvini o'rab, exception'larni
/// [Failure] ga aylantiradi.
Future<Either<Failure, T>> safeCall<T>(Future<T> Function() request) async {
  try {
    final result = await request();
    return Right(result);
  } on NetworkException catch (e) {
    return Left(NetworkFailure(e.message));
  } on ServerException catch (e) {
    return Left(ServerFailure(e.message, statusCode: e.statusCode, code: e.code, data: e.data));
  } on LocationException catch (e) {
    return Left(LocationFailure(e.reason, e.message));
  } on CacheException catch (e) {
    return Left(CacheFailure(e.message));
  } on DioException catch (e) {
    final mapped = mapDioError(e);
    if (mapped is NetworkException) return Left(NetworkFailure(mapped.message));
    if (mapped is ServerException) {
      return Left(ServerFailure(mapped.message, statusCode: mapped.statusCode, code: mapped.code, data: mapped.data));
    }
    return Left(ServerFailure(mapped.message));
  } catch (e) {
    return Left(UnknownFailure(e.toString()));
  }
}
