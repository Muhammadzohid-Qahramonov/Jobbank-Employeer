import '../../../../src.dart';

/// Bildirishnoma turi — ikonka va rangni belgilaydi (dizayn E8.3).
enum NotificationType {
  /// Tezkor buyurtma so'rovi — qizil ⚡.
  quickOrder,

  /// Yangi (oddiy) buyurtma / buyurtma holati — ko'k hujjat.
  newOrder,

  /// Yangi baho — sariq ★.
  rating,

  /// Buyurtma bekor qilindi — qizil ✕.
  cancelled,

  /// Haftalik hisobot — yashil grafik.
  report,

  /// Ish jadvali eslatmasi — ko'k kalendar.
  schedule,

  /// Profil (MyID) tasdiqlandi — yashil qalqon.
  verified,

  /// Chatdagi yangi xabar — ko'k xabar belgisi.
  chat,

  /// Boshqa tizim xabarlari (obuna, e'lon va h.k.) — ℹ️.
  system,
}

class NotificationEntity extends Equatable {
  final String id;
  final NotificationType type;

  /// Serverdagi aniq tur (`new_order`, `quick_order`, `order_status`,
  /// `order_cancelled`, `new_review`, `weekly_report`, `schedule_reminder`,
  /// `profile_verified`, `chat_message`, `system`, ...) — bosilganda qaysi
  /// sahifa ochilishi shu bo'yicha ([NotificationLinks]).
  final String kind;
  final String title;
  final String body;
  final DateTime date;
  final bool read;

  /// Bosilganda ochiladigan buyurtma.
  final String? orderNumber;

  /// Yangi baho (1..5) — kartada yulduzlar bilan ko'rsatiladi.
  final int? rating;

  const NotificationEntity({
    required this.id,
    required this.type,
    this.kind = '',
    required this.title,
    required this.body,
    required this.date,
    this.read = false,
    this.orderNumber,
    this.rating,
  });

  NotificationEntity markRead() => read ? this : copyWith(read: true);

  NotificationEntity copyWith({bool? read}) => NotificationEntity(
        id: id,
        type: type,
        kind: kind,
        title: title,
        body: body,
        date: date,
        read: read ?? this.read,
        orderNumber: orderNumber,
        rating: rating,
      );

  @override
  List<Object?> get props => [id, type, kind, title, body, date, read, orderNumber, rating];
}

/// Bildirishnomalar ro'yxati (1-sahifa) va serverdagi o'qilmaganlar soni
/// (`unread_count` — 1-sahifadan tashqaridagilar ham).
typedef NotificationsResult = ({List<NotificationEntity> items, int unreadCount});

/// Real vaqt: yangi yoki yangilangan bildirishnoma va (bo'lsa) o'qilmaganlar soni.
typedef NotificationLiveEvent = ({NotificationEntity item, int? unreadCount});
