import '../../../../src.dart';

abstract interface class ReviewsRemoteDataSource {
  Future<RatingSummaryEntity> getSummary();

  Future<ReviewEntity> reply(String reviewId, String text);
}

@LazySingleton(as: ReviewsRemoteDataSource)
class ReviewsRemoteDataSourceImpl implements ReviewsRemoteDataSource {
  final Dio _dio;

  ReviewsRemoteDataSourceImpl(this._dio);

  static DateTime _day(int offset, [int hour = 12]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset, hour);
  }

  /// STATIK: dizayndagi sharhlar (E7.1).
  late RatingSummaryEntity _summary = RatingSummaryEntity(
    average: 4.9,
    total: 128,
    distribution: const {5: 108, 4: 14, 3: 4, 2: 1, 1: 1},
    tags: const [
      ReviewTagEntity('⚡', 'Tez keldi', 86),
      ReviewTagEntity('🛠', 'Sifatli ish', 74),
      ReviewTagEntity('😊', 'Xushmuomala', 61),
      ReviewTagEntity('🧹', 'Toza ishladi', 40),
      ReviewTagEntity('💰', 'Narx adolatli', 33),
    ],
    reviews: [
      ReviewEntity(
        id: 'r1',
        clientName: 'Sardor Nazarov',
        serviceTitle: 'Smesitel almashtirish',
        rating: 5,
        text: 'Juda tez keldi, hammasini sifatli va toza qilib berdi. Rahmat!',
        date: _day(0, 11),
      ),
      ReviewEntity(
        id: 'r2',
        clientName: 'Jasur Toshmatov',
        serviceTitle: "Suv isitgich o'rnatish",
        rating: 4,
        text: 'Ish yaxshi, lekin 20 daqiqa kechikdi.',
        date: _day(-3, 10),
        reply: "Uzr, tirbandlik bo'ldi. Keyingi safar oldinroq chiqaman!",
      ),
      ReviewEntity(
        id: 'r3',
        clientName: 'Gulnora Karimova',
        serviceTitle: "Lyustra o'rnatish",
        rating: 5,
        date: _day(-1, 18),
      ),
      ReviewEntity(
        id: 'r4',
        clientName: 'Otabek Rasulov',
        serviceTitle: 'Kanalizatsiyani tozalash',
        rating: 5,
        text: "Hidi ham qolmadi, tavsiya qilaman.",
        date: _day(-12, 13),
      ),
    ],
  );

  /// API rejimidagi oxirgi natija (javob yozilganda yangilanadi).
  RatingSummaryEntity? _remote;

  static ReviewEntity fromJson(Map<String, dynamic> json) {
    final user = jsonMap(json['user']);
    final service = jsonMap(json['service']);
    return ReviewEntity(
      id: jsonString(json['id']),
      clientName: jsonStringOrNull(user['full_name']) ?? 'Mijoz',
      serviceTitle: jsonString(service['title']),
      rating: jsonInt(json['rating'], 5).clamp(1, 5).toInt(),
      text: jsonString(json['comment']),
      date: jsonDate(json['created_at'])?.toLocal() ?? DateTime.now(),
      reply: jsonStringOrNull(json['reply']),
      // `images: ["https://…/reviews/a.jpg"]` (yoki `{url}` obyektlari).
      images: [
        for (final item in jsonList(json['images'] ?? json['photos'] ?? json['media']))
          if ((item is Map ? jsonStringOrNull(jsonMap(item)['url'] ?? jsonMap(item)['path']) : jsonStringOrNull(item))
              case final url? when url.isNotEmpty)
            ApiConst.imageUrl(url),
      ],
      clientAvatar: _avatar(user['avatar']),
    );
  }

  static String? _avatar(dynamic value) {
    final url = jsonStringOrNull(value);
    if (url == null || url.isEmpty || url.contains('ui-avatars.com')) return null;
    return ApiConst.imageUrl(url);
  }

  /// Teg kaliti → emoji (`fast, quality, polite, cheap, recommend, master`).
  static const Map<String, String> _tagEmoji = {
    'fast': '⚡',
    'quality': '🛠',
    'polite': '😊',
    'cheap': '💰',
    'recommend': '👍',
    'master': '🏆',
  };

  /// `GET /provider/reviews/summary` (+ `tags`) va `GET /provider/reviews` (E7.1).
  @override
  Future<RatingSummaryEntity> getSummary() async {
    if (StaticMode.enabled) {
      await StaticMode.delay(400);
      return _summary;
    }
    return dioGuard(() async {
      final responses = await Future.wait([
        _dio.get(ApiConst.reviewsSummary),
        _dio.get(ApiConst.reviews, queryParameters: {'per_page': 50, 'page': 1}),
      ]);
      final summary = ApiEnvelope.dataMap(responses[0].data);
      final distribution = <int, int>{for (var r = 5; r >= 1; r--) r: 0};
      for (final item in jsonList(summary['breakdown'])) {
        final map = jsonMap(item);
        final rating = jsonInt(map['rating']);
        if (distribution.containsKey(rating)) distribution[rating] = jsonInt(map['count']);
      }
      return _remote = RatingSummaryEntity(
        average: jsonDouble(summary['average_rating']),
        total: jsonInt(summary['total_reviews']),
        distribution: distribution,
        tags: [
          for (final item in jsonList(summary['tags']))
            if (jsonMap(item) case final tag)
              ReviewTagEntity(
                _tagEmoji[jsonString(tag['key'])] ?? '✨',
                jsonStringOrNull(tag['title']) ?? jsonString(tag['title_uz']),
                jsonInt(tag['count']),
              ),
        ],
        reviews: [for (final json in ApiEnvelope.list(responses[1].data, 'reviews')) fromJson(json)],
      );
    });
  }

  /// `POST /provider/reviews/{id}/reply {reply}`.
  @override
  Future<ReviewEntity> reply(String reviewId, String text) async {
    if (StaticMode.enabled) {
      await StaticMode.delay(300);
      late ReviewEntity updated;
      _summary = _summary.copyWith(reviews: [
        for (final r in _summary.reviews)
          if (r.id == reviewId) updated = r.copyWith(reply: text) else r,
      ]);
      return updated;
    }
    return dioGuard(() async {
      final response = await _dio.post(ApiConst.reviewReply(int.parse(reviewId)), data: {'reply': text});
      final data = ApiEnvelope.dataMap(response.data);
      final reply = jsonStringOrNull(data['reply']) ?? text;
      final current = _remote;
      ReviewEntity? updated;
      if (current != null) {
        _remote = current.copyWith(reviews: [
          for (final r in current.reviews)
            if (r.id == reviewId) updated = r.copyWith(reply: reply) else r,
        ]);
      }
      return updated ??
          ReviewEntity(id: reviewId, clientName: '', serviceTitle: '', rating: 5, date: DateTime.now(), reply: reply);
    });
  }
}
