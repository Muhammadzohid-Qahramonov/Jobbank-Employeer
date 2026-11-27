part of 'reviews_bloc.dart';

class ReviewsState extends Equatable {
  final RequestStatus status;
  final RatingSummaryEntity? summary;
  final String? error;

  const ReviewsState({this.status = RequestStatus.initial, this.summary, this.error});

  ReviewsState copyWith({RequestStatus? status, RatingSummaryEntity? summary, String? error}) {
    return ReviewsState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, summary, error];
}
