import '../../../../../src.dart';

part 'reviews_event.dart';
part 'reviews_state.dart';

/// "Reyting va sharhlar" sahifasi uchun.
@injectable
class ReviewsBloc extends Bloc<ReviewsEvent, ReviewsState> {
  final GetReviewsUseCase _getReviews;
  final ReplyReviewUseCase _reply;

  ReviewsBloc(this._getReviews, this._reply) : super(const ReviewsState()) {
    on<ReviewsStarted>(_onStarted);
    on<ReviewReplied>(_onReplied);
  }

  Future<void> _onStarted(ReviewsStarted event, Emitter<ReviewsState> emit) async {
    if (!event.silent) emit(state.copyWith(status: RequestStatus.loading));
    final result = await _getReviews(const NoParams());
    result.fold(
      (failure) {
        // Fon yangilanishida xato bo'lsa — eski ma'lumot ko'rinib turadi.
        if (event.silent && state.status == RequestStatus.success) return;
        emit(state.copyWith(status: RequestStatus.failure, error: failure.message));
      },
      (summary) => emit(state.copyWith(status: RequestStatus.success, summary: summary)),
    );
    event.done?.complete();
  }


  Future<void> _onReplied(ReviewReplied event, Emitter<ReviewsState> emit) async {
    final summary = state.summary;
    if (summary == null) return;
    final result = await _reply(ReplyReviewParams(reviewId: event.reviewId, text: event.text));
    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (review) => emit(state.copyWith(
        summary: summary.copyWith(reviews: [
          for (final r in summary.reviews) r.id == review.id ? review : r,
        ]),
      )),
    );
  }
}
