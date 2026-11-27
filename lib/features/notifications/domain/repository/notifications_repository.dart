import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class NotificationsRepository {
  Future<Either<Failure, List<NotificationEntity>>> getNotifications();

  Future<Either<Failure, Unit>> markAllRead();
}
