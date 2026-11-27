import '../../../../src.dart';

/// Push-bildirishnoma ma'lumoti (dizayn E11.4 · "Push bildirishnomalar").
///
/// Sarlavha va matn serverdan tayyor keladi (masalan "⚡ Tezkor buyurtma",
/// "Yangi buyurtma", "Buyurtma bekor qilindi", "Yangi sharh · 5 ★").
/// Bosilganda tegishli sahifa ochiladi: tezkor so'rov (E2.3), buyurtma
/// tafsiloti (E3.3) yoki sharhlar (E7.1).
///
/// API: FCM ulanganda `RemoteMessage.data` dan [PushPayload.fromData] bilan
/// o'qiladi va `onMessageOpenedApp` da [route] ga o'tiladi.
class PushPayload extends Equatable {
  final NotificationType type;
  final String title;
  final String body;
  final String? orderNumber;

  const PushPayload({required this.type, required this.title, required this.body, this.orderNumber});

  /// `{"type": "quick_order", "title": "...", "body": "...", "order": "JB-2495"}`.
  factory PushPayload.fromData(Map<String, dynamic> data) {
    final type = switch (data['type']) {
      'quick_order' || 'tezkor_order' => NotificationType.quickOrder,
      'new_order' => NotificationType.newOrder,
      'rating' || 'review' => NotificationType.rating,
      'cancelled' => NotificationType.cancelled,
      'report' => NotificationType.report,
      'schedule' => NotificationType.schedule,
      _ => NotificationType.verified,
    };
    return PushPayload(
      type: type,
      title: '${data['title'] ?? ''}',
      body: '${data['body'] ?? ''}',
      orderNumber: data['order'] as String?,
    );
  }

  /// Bosilganda ochiladigan sahifa.
  String get route {
    final number = orderNumber;
    return switch (type) {
      NotificationType.quickOrder || NotificationType.newOrder when number != null =>
        AppRoutes.quickRequestPath(number),
      NotificationType.cancelled when number != null => AppRoutes.orderDetailPath(number),
      NotificationType.rating => AppRoutes.reviews,
      NotificationType.report => AppRoutes.earnings,
      NotificationType.schedule => AppRoutes.schedule,
      _ => AppRoutes.notifications,
    };
  }

  @override
  List<Object?> get props => [type, title, body, orderNumber];
}
