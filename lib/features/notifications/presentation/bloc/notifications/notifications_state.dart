part of 'notifications_bloc.dart';

class NotificationsState extends Equatable {
  final RequestStatus status;
  final List<NotificationEntity> items;

  /// Serverdagi o'qilmaganlar soni (`unread_count` — 1-sahifadan
  /// tashqaridagilar ham); 🔔 belgisi shu bo'yicha.
  final int unread;
  final String? error;

  /// Ilova ochiq paytda kelgan yangi (o'qilmagan) bildirishnomalar soni —
  /// har biri uchun kichik vibratsiya ([PushListener]).
  final int arrived;

  const NotificationsState({
    this.status = RequestStatus.initial,
    this.items = const [],
    this.unread = 0,
    this.error,
    this.arrived = 0,
  });

  int get unreadCount => unread;

  NotificationsState copyWith({
    RequestStatus? status,
    List<NotificationEntity>? items,
    int? unread,
    String? error,
    int? arrived,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      unread: unread ?? this.unread,
      error: error,
      arrived: arrived ?? this.arrived,
    );
  }

  @override
  List<Object?> get props => [status, items, unread, error, arrived];
}
