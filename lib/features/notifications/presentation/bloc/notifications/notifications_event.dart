part of 'notifications_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

class NotificationsStarted extends NotificationsEvent {
  /// `true` — fon yangilanishi: skelet/xato ko'rsatilmaydi, eski ma'lumot qoladi.
  final bool silent;

  /// Pull-to-refresh tugaganini bildiradi.
  final RefreshSignal? done;

  const NotificationsStarted({this.silent = false, this.done});
}

/// Ilova ochiq paytda kelgan yangi bildirishnoma (Pusher `notification.created`;
/// keyin FCM `onMessage` ham shu yerga). Shu `id` li bildirishnoma ro'yxatda
/// bo'lmasa — boshiga o'qilmagan bo'lib qo'shiladi (belgidagi son +1).
class NotificationReceived extends NotificationsEvent {
  final NotificationEntity notification;

  const NotificationReceived(this.notification);

  @override
  List<Object?> get props => [notification];
}

/// "O'qildi" — barchasini o'qilgan deb belgilash.
class NotificationsMarkedRead extends NotificationsEvent {
  const NotificationsMarkedRead();
}

/// Real vaqt tinglash (ilova oldinda bo'lganda).
class NotificationsWatchStarted extends NotificationsEvent {
  const NotificationsWatchStarted();
}

/// Ilova fonga o'tdi / chiqildi — tinglash to'xtaydi.
class NotificationsWatchStopped extends NotificationsEvent {
  const NotificationsWatchStopped();
}
