part of 'reviews_bloc.dart';

sealed class ReviewsEvent extends Equatable {
  const ReviewsEvent();

  @override
  List<Object?> get props => [];
}

class ReviewsStarted extends ReviewsEvent {
  const ReviewsStarted();
}

class ReviewReplied extends ReviewsEvent {
  final String reviewId;
  final String text;

  const ReviewReplied(this.reviewId, this.text);

  @override
  List<Object?> get props => [reviewId, text];
}
