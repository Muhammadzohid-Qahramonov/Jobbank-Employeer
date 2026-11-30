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

/// "O'qildi" — barchasini o'qilgan deb belgilash.
class NotificationsMarkedRead extends NotificationsEvent {
  const NotificationsMarkedRead();
}
