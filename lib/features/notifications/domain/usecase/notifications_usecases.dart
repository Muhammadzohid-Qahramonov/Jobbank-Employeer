import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetNotificationsUseCase extends BaseUseCase<List<NotificationEntity>, NoParams> {
  final NotificationsRepository _repository;

  GetNotificationsUseCase(this._repository);

  @override
  Future<Either<Failure, List<NotificationEntity>>> call(NoParams params) =>
      _repository.getNotifications();
}

@lazySingleton
class MarkNotificationsReadUseCase extends BaseUseCase<Unit, NoParams> {
  final NotificationsRepository _repository;

  MarkNotificationsReadUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.markAllRead();
}

/// Real vaqt: yangi bildirishnoma (`notification.created`).
@lazySingleton
class WatchNotificationsUseCase {
  final NotificationsRepository _repository;

  WatchNotificationsUseCase(this._repository);

  Stream<NotificationEntity> call() => _repository.watch();
}
