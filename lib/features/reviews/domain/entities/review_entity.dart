import '../../../../src.dart';

/// Ustaning javobi yuborilish holati.
enum ReplyStatus {
  /// Serverda saqlangan.
  sent,

  /// Yuborilmoqda.
  sending,

  /// Yuborilmadi — xato matni va "Qayta urinish".
  failed,
}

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

  /// Javob holati (yuborilmoqda / yuborilmadi).
  final ReplyStatus replyStatus;

  /// [ReplyStatus.failed] bo'lsa — xato matni.
  final String? replyError;

  /// Mijoz biriktirgan rasmlar (to'liq URL).
  final List<String> images;

  /// Mijozning profil rasmi.
  final String? clientAvatar;

  const ReviewEntity({
    required this.id,
    required this.clientName,
    required this.serviceTitle,
    required this.rating,
    required this.date,
    this.text = '',
    this.reply,
    this.replyStatus = ReplyStatus.sent,
    this.replyError,
    this.images = const [],
    this.clientAvatar,
  });

  ReviewEntity copyWith({String? reply, ReplyStatus? replyStatus, String? replyError, bool clearReply = false}) =>
      ReviewEntity(
        id: id,
        clientName: clientName,
        serviceTitle: serviceTitle,
        rating: rating,
        text: text,
        date: date,
        reply: clearReply ? null : (reply ?? this.reply),
        replyStatus: replyStatus ?? this.replyStatus,
        replyError: replyError,
        images: images,
        clientAvatar: clientAvatar,
      );

  @override
  List<Object?> get props =>
      [id, clientName, serviceTitle, rating, text, date, reply, replyStatus, replyError, images, clientAvatar];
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
