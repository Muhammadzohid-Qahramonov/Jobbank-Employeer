import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: NotificationsRepository)
class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDataSource _remote;

  NotificationsRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, NotificationsResult>> getNotifications() => safeCall(_remote.getNotifications);

  @override
  Stream<NotificationLiveEvent> watch() => _remote.watch();

  @override
  Future<Either<Failure, Unit>> markAllRead() => safeCall(() async {
        await _remote.markAllRead();
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> markRead(String id) => safeCall(() async {
        await _remote.markRead(id);
        return unit;
      });
}
