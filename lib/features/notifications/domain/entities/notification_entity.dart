import '../../../../src.dart';

/// Bildirishnoma turi — ikonka va rangni belgilaydi (dizayn E8.3).
enum NotificationType {
  /// Tezkor buyurtma so'rovi — qizil ⚡.
  quickOrder,

  /// Yangi (oddiy) buyurtma — ko'k hujjat.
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
}

class NotificationEntity extends Equatable {
  final String id;
  final NotificationType type;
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
    required this.title,
    required this.body,
    required this.date,
    this.read = false,
    this.orderNumber,
    this.rating,
  });

  NotificationEntity markRead() => NotificationEntity(
        id: id,
        type: type,
        title: title,
        body: body,
        date: date,
        read: true,
        orderNumber: orderNumber,
        rating: rating,
      );

  @override
  List<Object?> get props => [id, type, title, body, date, read, orderNumber, rating];
}
