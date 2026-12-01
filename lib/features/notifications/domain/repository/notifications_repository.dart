import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class NotificationsRepository {
  Future<Either<Failure, List<NotificationEntity>>> getNotifications();

  Future<Either<Failure, Unit>> markAllRead();

  /// Real vaqt: yangi bildirishnoma (ilova ochiq paytda).
  Stream<NotificationEntity> watch();
}
