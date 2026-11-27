part of 'notifications_bloc.dart';

class NotificationsState extends Equatable {
  final RequestStatus status;
  final List<NotificationEntity> items;
  final String? error;

  const NotificationsState({
    this.status = RequestStatus.initial,
    this.items = const [],
    this.error,
  });

  int get unreadCount => items.where((n) => !n.read).length;

  NotificationsState copyWith({
    RequestStatus? status,
    List<NotificationEntity>? items,
    String? error,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, items, error];
}
