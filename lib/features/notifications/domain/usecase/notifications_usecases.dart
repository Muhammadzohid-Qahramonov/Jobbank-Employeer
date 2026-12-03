import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetNotificationsUseCase extends BaseUseCase<NotificationsResult, NoParams> {
  final NotificationsRepository _repository;

  GetNotificationsUseCase(this._repository);

  @override
  Future<Either<Failure, NotificationsResult>> call(NoParams params) => _repository.getNotifications();
}

@lazySingleton
class MarkNotificationsReadUseCase extends BaseUseCase<Unit, NoParams> {
  final NotificationsRepository _repository;

  MarkNotificationsReadUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.markAllRead();
}

/// Bittasini o'qilgan deb belgilash (`POST /provider/notifications/{id}/read`).
@lazySingleton
class MarkNotificationReadUseCase extends BaseUseCase<Unit, String> {
  final NotificationsRepository _repository;

  MarkNotificationReadUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(String params) => _repository.markRead(params);
}

/// Real vaqt: yangi / yangilangan bildirishnoma (`notification.created`,
/// `notification.updated`).
@lazySingleton
class WatchNotificationsUseCase {
  final NotificationsRepository _repository;

  WatchNotificationsUseCase(this._repository);

  Stream<NotificationLiveEvent> call() => _repository.watch();
}
