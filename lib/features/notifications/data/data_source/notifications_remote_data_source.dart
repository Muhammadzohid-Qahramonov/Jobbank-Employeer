import '../../../../src.dart';

abstract interface class NotificationsRemoteDataSource {
  Future<List<NotificationEntity>> getNotifications();

  Future<void> markAllRead();
}

@LazySingleton(as: NotificationsRemoteDataSource)
class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  final Dio _dio;

  NotificationsRemoteDataSourceImpl(this._dio);

  static DateTime _day(int offset, [int hour = 0, int minute = 0]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset, hour, minute);
  }

  /// STATIK: dizayndagi bildirishnomalar (E8.3).
  late List<NotificationEntity> _items = [
    NotificationEntity(
      id: 'n1',
      type: NotificationType.quickOrder,
      title: "Tezkor buyurtma so'rovi",
      body: 'Kran almashtirish · Chilonzor 9-kv, 2.4 km. 1 daqiqa ichida javob bering',
      date: DateTime.now().subtract(const Duration(minutes: 2)),
      orderNumber: 'JB-2495',
    ),
    NotificationEntity(
      id: 'n2',
      type: NotificationType.rating,
      title: 'Yangi baho: 5 ★',
      body: 'Sardor N.: «Juda tez va sifatli ishladi, rahmat!»',
      date: DateTime.now().subtract(const Duration(hours: 1)),
      rating: 5,
    ),
    NotificationEntity(
      id: 'n3',
      type: NotificationType.cancelled,
      title: 'Buyurtma bekor qilindi',
      body: "Mijoz JB-20482 buyurtmasini bekor qildi. Vaqtingiz bo'shadi.",
      date: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    NotificationEntity(
      id: 'n4',
      type: NotificationType.report,
      title: 'Haftalik hisobot tayyor',
      body: "Bu hafta 1 860 000 so'm ishladingiz — o'tgan haftadan 12% ko'p",
      date: _day(-1, 20),
      read: true,
    ),
    NotificationEntity(
      id: 'n5',
      type: NotificationType.schedule,
      title: 'Ish jadvali eslatmasi',
      body: 'Ertaga ish kuningiz 09:00 da boshlanadi',
      date: _day(-1, 18, 30),
      read: true,
    ),
    NotificationEntity(
      id: 'n6',
      type: NotificationType.verified,
      title: 'Profilingiz tasdiqlandi',
      body: 'MyID orqali shaxsingiz tasdiqlandi. Endi buyurtmalar qabul qila olasiz.',
      date: _day(-3, 12),
      read: true,
    ),
  ];

  /// `notification_type` → tur (backend qiymatlari: `new_order`, `tezkor_order`,
  /// `order_cancelled`, `new_review` va h.k.).
  static NotificationType _type(String value) {
    final v = value.toLowerCase();
    if (v.contains('cancel') || v.contains('reject')) return NotificationType.cancelled;
    if (v.contains('review') || v.contains('rating') || v.contains('rate')) return NotificationType.rating;
    if (v.contains('report') || v.contains('earning') || v.contains('stat')) return NotificationType.report;
    if (v.contains('schedule') || v.contains('remind')) return NotificationType.schedule;
    if (v.contains('verif') || v.contains('approv')) return NotificationType.verified;
    if (v.contains('tezkor') || v.contains('quick') || v.contains('urgent')) return NotificationType.quickOrder;
    return NotificationType.newOrder;
  }

  static NotificationEntity _fromJson(Map<String, dynamic> json) {
    final s = AppStrings(AppLocale.current);
    final type = _type(jsonString(json['notification_type']));
    final order = jsonMap(json['order']);
    final orderId = jsonIntOrNull(json['order_id'] ?? order['id']);
    final number = orderId == null ? null : 'JB-$orderId';
    final address = jsonString(order['address']);
    final body = [if (number != null) number, if (address.isNotEmpty) address].join(' · ');
    return NotificationEntity(
      id: jsonString(json['id']),
      type: type,
      title: s.notificationTitle(type),
      body: body.isEmpty ? jsonString(json['notification_type']) : body,
      date: (jsonDate(json['sent_at']) ?? jsonDate(json['created_at']))?.toLocal() ?? DateTime.now(),
      read: jsonBool(json['is_read']) || json['read_at'] != null,
      orderNumber: number,
    );
  }

  /// `GET /provider/notifications?per_page=50`.
  @override
  Future<List<NotificationEntity>> getNotifications() async {
    if (StaticMode.enabled) {
      await StaticMode.delay(300);
      return List.unmodifiable(_items);
    }
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.notifications, queryParameters: {'per_page': 50, 'page': 1});
      return [for (final json in ApiEnvelope.list(response.data, 'notifications')) _fromJson(json)];
    });
  }

  /// `POST /provider/notifications/mark-all-read`.
  @override
  Future<void> markAllRead() async {
    if (StaticMode.enabled) {
      _items = [for (final n in _items) n.markRead()];
      return;
    }
    await dioGuard(() async {
      final response = await _dio.post(ApiConst.notificationsReadAll);
      ApiEnvelope.ensure(response.data);
    });
  }
}
