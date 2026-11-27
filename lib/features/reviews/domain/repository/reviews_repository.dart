import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class ReviewsRepository {
  /// Reyting xulosasi va sharhlar.
  Future<Either<Failure, RatingSummaryEntity>> getSummary();

  /// Sharhga javob yozish.
  Future<Either<Failure, ReviewEntity>> reply(String reviewId, String text);
}
