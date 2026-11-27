import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: ReviewsRepository)
class ReviewsRepositoryImpl implements ReviewsRepository {
  final ReviewsRemoteDataSource _remote;

  ReviewsRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, RatingSummaryEntity>> getSummary() => safeCall(_remote.getSummary);

  @override
  Future<Either<Failure, ReviewEntity>> reply(String reviewId, String text) =>
      safeCall(() => _remote.reply(reviewId, text));
}
