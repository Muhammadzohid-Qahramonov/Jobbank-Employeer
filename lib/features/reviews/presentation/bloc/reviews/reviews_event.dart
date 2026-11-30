part of 'reviews_bloc.dart';

sealed class ReviewsEvent extends Equatable {
  const ReviewsEvent();

  @override
  List<Object?> get props => [];
}

class ReviewsStarted extends ReviewsEvent {
  /// `true` — fon yangilanishi: skelet/xato ko'rsatilmaydi, eski ma'lumot qoladi.
  final bool silent;

  /// Pull-to-refresh tugaganini bildiradi.
  final RefreshSignal? done;

  const ReviewsStarted({this.silent = false, this.done});
}

class ReviewReplied extends ReviewsEvent {
  final String reviewId;
  final String text;

  const ReviewReplied(this.reviewId, this.text);

  @override
  List<Object?> get props => [reviewId, text];
}
