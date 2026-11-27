import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetReviewsUseCase extends BaseUseCase<RatingSummaryEntity, NoParams> {
  final ReviewsRepository _repository;

  GetReviewsUseCase(this._repository);

  @override
  Future<Either<Failure, RatingSummaryEntity>> call(NoParams params) => _repository.getSummary();
}

class ReplyReviewParams extends Equatable {
  final String reviewId;
  final String text;

  const ReplyReviewParams({required this.reviewId, required this.text});

  @override
  List<Object?> get props => [reviewId, text];
}

@lazySingleton
class ReplyReviewUseCase extends BaseUseCase<ReviewEntity, ReplyReviewParams> {
  final ReviewsRepository _repository;

  ReplyReviewUseCase(this._repository);

  @override
  Future<Either<Failure, ReviewEntity>> call(ReplyReviewParams params) =>
      _repository.reply(params.reviewId, params.text);
}
