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


  /// Javob darhol "yuborilmoqda" holatida ko'rinadi; xato bo'lsa —
  /// "yuborilmadi" va xato matni (chatdagi kabi).
  Future<void> _onReplied(ReviewReplied event, Emitter<ReviewsState> emit) async {
    final summary = state.summary;
    if (summary == null) return;
    final index = summary.reviews.indexWhere((r) => r.id == event.reviewId);
    if (index < 0) return;
    final previous = summary.reviews[index];
    _put(previous.copyWith(reply: event.text, replyStatus: ReplyStatus.sending), emit);
    final result = await _reply(ReplyReviewParams(reviewId: event.reviewId, text: event.text));
    result.fold(
      (failure) => _put(
        previous.copyWith(reply: event.text, replyStatus: ReplyStatus.failed, replyError: failure.message),
        emit,
      ),
      (review) => _put(previous.copyWith(reply: review.reply ?? event.text, replyStatus: ReplyStatus.sent), emit),
    );
  }

  void _put(ReviewEntity review, Emitter<ReviewsState> emit) {
    final summary = state.summary;
    if (summary == null) return;
    emit(state.copyWith(
      summary: summary.copyWith(reviews: [
        for (final r in summary.reviews) r.id == review.id ? review : r,
      ]),
    ));
  }
}
