import '../../../../src.dart';

/// Mijoz sharhi (dizayn E7.1).
class ReviewEntity extends Equatable {
  final String id;
  final String clientName;
  final String serviceTitle;
  final int rating;
  final String text;
  final DateTime date;

  /// Ustaning javobi.
  final String? reply;

  const ReviewEntity({
    required this.id,
    required this.clientName,
    required this.serviceTitle,
    required this.rating,
    required this.date,
    this.text = '',
    this.reply,
  });

  ReviewEntity copyWith({String? reply}) => ReviewEntity(
        id: id,
        clientName: clientName,
        serviceTitle: serviceTitle,
        rating: rating,
        text: text,
        date: date,
        reply: reply ?? this.reply,
      );

  @override
  List<Object?> get props => [id, clientName, serviceTitle, rating, text, date, reply];
}

/// "Mijozlar nimani yoqtirdi" tegi.
class ReviewTagEntity extends Equatable {
  final String emoji;
  final String title;
  final int count;

  const ReviewTagEntity(this.emoji, this.title, this.count);

  @override
  List<Object?> get props => [emoji, title, count];
}

/// Reyting xulosasi.
class RatingSummaryEntity extends Equatable {
  final double average;
  final int total;

  /// 5 → 1 yulduzlar soni: `{5: 108, 4: 14, ...}`.
  final Map<int, int> distribution;
  final List<ReviewTagEntity> tags;
  final List<ReviewEntity> reviews;

  const RatingSummaryEntity({
    required this.average,
    required this.total,
    required this.distribution,
    required this.tags,
    required this.reviews,
  });

  RatingSummaryEntity copyWith({List<ReviewEntity>? reviews}) => RatingSummaryEntity(
        average: average,
        total: total,
        distribution: distribution,
        tags: tags,
        reviews: reviews ?? this.reviews,
      );

  @override
  List<Object?> get props => [average, total, distribution, tags, reviews];
}
