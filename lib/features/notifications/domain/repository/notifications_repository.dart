import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class NotificationsRepository {
  /// Bildirishnomalar (yangilari birinchi) va o'qilmaganlar soni.
  Future<Either<Failure, NotificationsResult>> getNotifications();

  /// Barchasini o'qilgan deb belgilash.
  Future<Either<Failure, Unit>> markAllRead();

  /// Bittasini o'qilgan deb belgilash.
  Future<Either<Failure, Unit>> markRead(String id);

  /// Real vaqt: yangi / yangilangan bildirishnoma (ilova ochiq paytda).
  Stream<NotificationLiveEvent> watch();
}
