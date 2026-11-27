part of 'notifications_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

class NotificationsStarted extends NotificationsEvent {
  const NotificationsStarted();
}

/// "O'qildi" — barchasini o'qilgan deb belgilash.
class NotificationsMarkedRead extends NotificationsEvent {
  const NotificationsMarkedRead();
}
