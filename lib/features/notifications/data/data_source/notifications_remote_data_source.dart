import '../../../../src.dart';

abstract interface class NotificationsRemoteDataSource {
  Future<List<NotificationEntity>> getNotifications();

  Future<void> markAllRead();

  /// Real vaqt: `private-provider.{user_id}` → `notification.created`
  /// (`{notification: {...}}` — `GET /provider/notifications` elementi bilan bir xil).
  Stream<NotificationEntity> watch();
}

@LazySingleton(as: NotificationsRemoteDataSource)
class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  final Dio _dio;
  final RealtimeClient _realtime;

  NotificationsRemoteDataSourceImpl(this._dio, this._realtime);

  @override
  Stream<NotificationEntity> watch() {
    if (StaticMode.enabled) return const Stream.empty();
    return Stream.fromFuture(_realtime.myUserId()).asyncExpand(
      (me) => me == null
          ? const Stream<NotificationEntity>.empty()
          : _realtime
              .privateEvents('private-provider.$me', const ['notification.created'])
              .map((e) => jsonMap(e.data['notification'] ?? e.data))
              .where((json) => jsonString(json['id']).isNotEmpty)
              .map(_fromJson),
    );
  }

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

  /// `type` → tur: `new_order, quick_order, order_cancelled, order_status,
  /// new_review, weekly_report, schedule_reminder, profile_verified,
  /// chat_message, system`.
  static NotificationType _type(String value) => switch (value) {
        'quick_order' => NotificationType.quickOrder,
        'new_order' || 'order_status' || 'chat_message' => NotificationType.newOrder,
        'order_cancelled' => NotificationType.cancelled,
        'new_review' => NotificationType.rating,
        'weekly_report' => NotificationType.report,
        'schedule_reminder' => NotificationType.schedule,
        'profile_verified' => NotificationType.verified,
        _ => NotificationType.newOrder,
      };

  static NotificationEntity _fromJson(Map<String, dynamic> json) {
    final s = AppStrings(AppLocale.current);
    final type = _type(jsonString(json['type']));
    final data = jsonMap(json['data']);
    final order = jsonMap(json['order']);
    final orderId = jsonIntOrNull(data['order_id'] ?? json['order_id'] ?? order['id']);
    final number = jsonStringOrNull(data['order_number']) ?? (orderId == null ? null : 'JB-$orderId');
    final address = jsonString(data['address'] ?? order['address']);
    final fallbackBody = [if (number != null) number, if (address.isNotEmpty) address].join(' · ');
    return NotificationEntity(
      id: jsonString(json['id']),
      type: type,
      // Sarlavha va matn server tomonidan `Accept-Language` tilida yasaladi.
      title: jsonStringOrNull(json['title']) ?? s.notificationTitle(type),
      body: jsonStringOrNull(json['body']) ?? fallbackBody,
      date: (jsonDate(json['created_at']) ?? jsonDate(json['sent_at']))?.toLocal() ?? DateTime.now(),
      read: jsonBool(json['is_read']) || json['read_at'] != null,
      orderNumber: number,
      rating: type == NotificationType.rating ? jsonIntOrNull(data['rating']) : null,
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
      final response = await _dio.get(ApiConst.notifications, queryParameters: {'per_page': 50, 'page': 1, 'format': 'items'});
      return [for (final json in ApiEnvelope.list(response.data, 'items')) _fromJson(json)];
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
