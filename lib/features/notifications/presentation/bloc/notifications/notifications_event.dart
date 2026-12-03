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

/// Ilova ochiq paytda kelgan yangi yoki yangilangan bildirishnoma (Pusher
/// `notification.created` / `notification.updated` yoki FCM `onMessage`).
class NotificationReceived extends NotificationsEvent {
  final NotificationEntity notification;

  /// Serverdagi o'qilmaganlar soni (Pusher hodisasida bo'lsa).
  final int? unreadCount;

  /// Shu `id` ro'yxatda bo'lsa — o'rnida yangilansinmi. Push'dan yasalgan
  /// (kam ma'lumotli) nusxa uchun `false`: bor yozuv almashtirilmaydi.
  final bool replace;

  const NotificationReceived(this.notification, {this.unreadCount, this.replace = true});

  @override
  List<Object?> get props => [notification, unreadCount, replace];
}

/// "O'qildi" — barchasini o'qilgan deb belgilash.
class NotificationsMarkedRead extends NotificationsEvent {
  const NotificationsMarkedRead();
}

/// Bittasi ochildi (ro'yxatda yoki push bosildi) — o'qilgan.
class NotificationRead extends NotificationsEvent {
  final String id;

  const NotificationRead(this.id);

  @override
  List<Object?> get props => [id];
}

/// Real vaqt tinglash (ilova oldinda bo'lganda).
class NotificationsWatchStarted extends NotificationsEvent {
  const NotificationsWatchStarted();
}

/// Ilova fonga o'tdi / chiqildi — tinglash to'xtaydi.
class NotificationsWatchStopped extends NotificationsEvent {
  const NotificationsWatchStopped();
}
