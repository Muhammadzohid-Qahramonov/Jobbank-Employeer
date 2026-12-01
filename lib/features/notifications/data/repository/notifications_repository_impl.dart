import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: NotificationsRepository)
class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDataSource _remote;

  NotificationsRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, List<NotificationEntity>>> getNotifications() =>
      safeCall(_remote.getNotifications);

  @override
  Stream<NotificationEntity> watch() => _remote.watch();

  @override
  Future<Either<Failure, Unit>> markAllRead() => safeCall(() async {
        await _remote.markAllRead();
        return unit;
      });
}
