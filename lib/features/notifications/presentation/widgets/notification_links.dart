import '../../../../src.dart';

/// Bosilganda ochiladigan sahifa: [location] va qanday ochilishi —
/// `replace: true` — tab (`go`), `false` — ustiga (`push`).
typedef NotificationLink = ({String location, bool replace});

/// Bildirishnoma (ro'yxatda) yoki push bosilganda qaysi sahifa ochilishi —
/// ikkalasida bir xil qoida (server `type` bo'yicha):
/// * `chat_message` → buyurtma chati;
/// * `new_order`, `quick_order` → so'rov sahifasi (E2.3);
/// * `order_status`, `order_cancelled` → buyurtma tafsiloti (E3.3);
/// * `new_review` → sharhlar (E7.1); `weekly_report` → daromad (tab);
/// * `schedule_reminder` → ish jadvali; `profile_verified` → profil (tab);
/// * `subscription_expiring` / `subscription_expired` → bosh sahifa (tab).
abstract final class NotificationLinks {
  static NotificationLink? of(String type, String? orderNumber) {
    final number = (orderNumber ?? '').isEmpty ? null : orderNumber;
    return switch (type) {
      'chat_message' when number != null => (location: AppRoutes.orderChatPath(number), replace: false),
      'new_order' || 'quick_order' || 'tezkor_order' when number != null =>
        (location: AppRoutes.quickRequestPath(number), replace: false),
      'order_status' || 'order_cancelled' when number != null =>
        (location: AppRoutes.orderDetailPath(number), replace: false),
      'new_review' => (location: AppRoutes.reviews, replace: false),
      'weekly_report' => (location: AppRoutes.earnings, replace: true),
      'schedule_reminder' => (location: AppRoutes.schedule, replace: false),
      'profile_verified' => (location: AppRoutes.profile, replace: true),
      'subscription_expiring' || 'subscription_expired' => (location: AppRoutes.home, replace: true),
      _ => null,
    };
  }

  /// Ro'yxatdagi bildirishnoma; sahifasi yo'q bo'lsa — `null` (faqat o'qilgan bo'ladi).
  static NotificationLink? ofItem(NotificationEntity item) => of(item.kind, item.orderNumber);

  /// Push `data`: `{"type": "quick_order", "order_number": "JB-2495", ...}`.
  /// Sahifasi yo'q push — bildirishnomalar ro'yxati.
  static NotificationLink fromPush(Map<String, dynamic> data) =>
      of(typeOf(data), orderNumberOf(data)) ?? (location: AppRoutes.notifications, replace: false);

  static String typeOf(Map<String, dynamic> data) => jsonString(data['type'] ?? data['kind']);

  /// `order_number` ("JB-123") yoki `order_id` (123).
  static String? orderNumberOf(Map<String, dynamic> data) {
    final number = jsonStringOrNull(data['order_number']);
    if (number != null && number.isNotEmpty) return number;
    final id = jsonIntOrNull(data['order_id']);
    return id == null ? null : 'JB-$id';
  }
}
