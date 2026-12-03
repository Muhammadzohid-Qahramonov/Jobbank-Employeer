import '../../../../src.dart';

abstract interface class NotificationsRemoteDataSource {
  /// So'nggi bildirishnomalar (1-sahifa) va o'qilmaganlar soni.
  Future<NotificationsResult> getNotifications();

  Future<void> markAllRead();

  Future<void> markRead(String id);

  /// Real vaqt: `private-provider.{user_id}` → `notification.created` /
  /// `notification.updated` (`{notification: {...}, unread_count}` yoki
  /// bildirishnomaning o'zi — `GET /provider/notifications` elementi bilan bir xil).
  Stream<NotificationLiveEvent> watch();
}

/// Usta bildirishnomalari — mobil API (🔒):
/// `GET /provider/notifications` (`unread_count` bilan), `POST
/// /provider/notifications/{id}/read`, `POST /provider/notifications/mark-all-read`.
/// Server buyurtma holati o'zgarganda o'zi yozadi (va push yuboradi).
@LazySingleton(as: NotificationsRemoteDataSource)
class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  static const int _perPage = 50;

  final Dio _dio;
  final RealtimeClient _realtime;

  NotificationsRemoteDataSourceImpl(this._dio, this._realtime);

  @override
  Stream<NotificationLiveEvent> watch() {
    if (StaticMode.enabled) return const Stream.empty();
    return Stream.fromFuture(_realtime.myUserId()).asyncExpand(
      (me) => me == null
          ? const Stream<NotificationLiveEvent>.empty()
          : _realtime
              .privateEvents('private-provider.$me', const ['notification.created', 'notification.updated'])
              .map((e) {
                final payload = e.data;
                final raw = payload['notification'] is Map ? jsonMap(payload['notification']) : payload;
                return (raw: raw, unread: jsonIntOrNull(payload['unread_count']));
              })
              .where((e) => jsonString(e.raw['id']).isNotEmpty)
              .map((e) => (item: _fromJson(e.raw), unreadCount: e.unread)),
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
      kind: 'quick_order',
      title: "Tezkor buyurtma so'rovi",
      body: 'Kran almashtirish · Chilonzor 9-kv, 2.4 km. 1 daqiqa ichida javob bering',
      date: DateTime.now().subtract(const Duration(minutes: 2)),
      orderNumber: 'JB-2495',
    ),
    NotificationEntity(
      id: 'n2',
      type: NotificationType.rating,
      kind: 'new_review',
      title: 'Yangi baho: 5 ★',
      body: 'Sardor N.: «Juda tez va sifatli ishladi, rahmat!»',
      date: DateTime.now().subtract(const Duration(hours: 1)),
      rating: 5,
    ),
    NotificationEntity(
      id: 'n3',
      type: NotificationType.cancelled,
      kind: 'order_cancelled',
      title: 'Buyurtma bekor qilindi',
      body: "Mijoz JB-20482 buyurtmasini bekor qildi. Vaqtingiz bo'shadi.",
      date: DateTime.now().subtract(const Duration(hours: 3)),
      orderNumber: 'JB-20482',
    ),
    NotificationEntity(
      id: 'n4',
      type: NotificationType.report,
      kind: 'weekly_report',
      title: 'Haftalik hisobot tayyor',
      body: "Bu hafta 1 860 000 so'm ishladingiz — o'tgan haftadan 12% ko'p",
      date: _day(-1, 20),
      read: true,
    ),
    NotificationEntity(
      id: 'n5',
      type: NotificationType.schedule,
      kind: 'schedule_reminder',
      title: 'Ish jadvali eslatmasi',
      body: 'Ertaga ish kuningiz 09:00 da boshlanadi',
      date: _day(-1, 18, 30),
      read: true,
    ),
    NotificationEntity(
      id: 'n6',
      type: NotificationType.verified,
      kind: 'profile_verified',
      title: 'Profilingiz tasdiqlandi',
      body: 'MyID orqali shaxsingiz tasdiqlandi. Endi buyurtmalar qabul qila olasiz.',
      date: _day(-3, 12),
      read: true,
    ),
  ];

  NotificationsResult _staticResult() =>
      (items: List<NotificationEntity>.unmodifiable(_items), unreadCount: _items.where((n) => !n.read).length);

  static NotificationEntity _fromJson(Map<String, dynamic> json) {
    final s = AppStrings(AppLocale.current);
    final data = jsonMap(json['data']);
    final kind = jsonString(json['type'] ?? json['kind'] ?? data['type']);
    final type = notificationTypeFromApi(kind);
    final order = jsonMap(json['order']);
    final orderId = jsonIntOrNull(data['order_id'] ?? json['order_id'] ?? order['id']);
    final number = jsonStringOrNull(data['order_number'] ?? json['order_number']) ?? (orderId == null ? null : 'JB-$orderId');
    final address = jsonString(data['address'] ?? order['address']);
    final fallbackBody = [if (number != null) number, if (address.isNotEmpty) address].join(' · ');
    return NotificationEntity(
      id: jsonString(json['id']),
      type: type,
      kind: kind,
      // Sarlavha va matn server tomonidan `Accept-Language` tilida yasaladi.
      title: jsonStringOrNull(json['title']) ?? s.notificationTitle(type),
      body: jsonStringOrNull(json['body']) ?? fallbackBody,
      date: (jsonDate(json['created_at']) ?? jsonDate(json['sent_at']))?.toLocal() ?? DateTime.now(),
      read: jsonBool(json['is_read']) || json['read_at'] != null,
      orderNumber: number,
      rating: type == NotificationType.rating ? jsonIntOrNull(data['rating'] ?? json['rating']) : null,
    );
  }

  /// `GET /provider/notifications?per_page=50` → `data.items[]` va
  /// `unread_count` (`data` ichida yoki `meta` da; bo'lmasa — ro'yxatdan sanaladi).
  @override
  Future<NotificationsResult> getNotifications() async {
    if (StaticMode.enabled) {
      await StaticMode.delay(300);
      return _staticResult();
    }
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.notifications,
        queryParameters: {'per_page': _perPage, 'page': 1, 'format': 'items'},
      );
      final items = [for (final json in ApiEnvelope.list(response.data, 'items')) _fromJson(json)];
      final body = jsonMap(response.data);
      final data = body['data'] is Map ? jsonMap(body['data']) : const <String, dynamic>{};
      final unread = jsonIntOrNull(
        data['unread_count'] ?? jsonMap(data['meta'])['unread_count'] ?? jsonMap(body['meta'])['unread_count'],
      );
      return (items: items, unreadCount: unread ?? items.where((n) => !n.read).length);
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

  /// `POST /provider/notifications/{id}/read` (idempotent).
  @override
  Future<void> markRead(String id) async {
    if (StaticMode.enabled) {
      _items = [for (final n in _items) n.id == id ? n.markRead() : n];
      return;
    }
    await dioGuard(() async {
      final response = await _dio.post(ApiConst.notificationRead(id));
      ApiEnvelope.ensure(response.data);
    });
  }
}

/// API `type` → tur: `new_order, quick_order, order_cancelled, order_status,
/// new_review, weekly_report, schedule_reminder, profile_verified,
/// chat_message, system` (bildirishnomalar ro'yxati va push `data.type`).
NotificationType notificationTypeFromApi(String value) => switch (value) {
      'quick_order' || 'tezkor_order' => NotificationType.quickOrder,
      'new_order' || 'order_status' || 'order_taken' => NotificationType.newOrder,
      'order_cancelled' => NotificationType.cancelled,
      'new_review' => NotificationType.rating,
      'weekly_report' => NotificationType.report,
      'schedule_reminder' => NotificationType.schedule,
      'profile_verified' => NotificationType.verified,
      'chat_message' => NotificationType.chat,
      _ => NotificationType.system,
    };
