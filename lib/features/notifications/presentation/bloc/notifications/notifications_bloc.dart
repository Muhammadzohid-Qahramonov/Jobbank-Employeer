import 'dart:async';

import '../../../../../src.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// Bildirishnomalar — ilova darajasida (bosh sahifadagi qizil nuqta uchun).
@injectable
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final GetNotificationsUseCase _get;
  final MarkNotificationsReadUseCase _markRead;
  final WatchNotificationsUseCase _watch;
  final WatchRealtimeReconnectUseCase _watchReconnect;

  NotificationsBloc(this._get, this._markRead, this._watch, this._watchReconnect)
      : super(const NotificationsState()) {
    on<NotificationsWatchStarted>(_onWatchStarted);
    on<NotificationsWatchStopped>(_onWatchStopped);
    on<NotificationsStarted>(_onStarted);
    on<NotificationsMarkedRead>(_onMarkedRead);
    on<NotificationReceived>(_onReceived);
  }

  /// Yuklangan ro'yxatda (o'qilgan / o'qilmagan) shu `id` bo'lsa — hech
  /// narsa o'zgarmaydi (push va Pusher ikkalasi kelsa ham bir marta sanaladi).
  /// Keyingi `GET` javobi ro'yxatni butunlay almashtiradi — server haqiqat.
  void _onReceived(NotificationReceived event, Emitter<NotificationsState> emit) {
    final id = event.notification.id;
    if (id.isEmpty || state.items.any((n) => n.id == id)) return;
    emit(state.copyWith(
      status: state.status == RequestStatus.initial ? RequestStatus.success : state.status,
      items: [event.notification, ...state.items],
    ));
  }

  Future<void> _onStarted(NotificationsStarted event, Emitter<NotificationsState> emit) async {
    if (!event.silent) emit(state.copyWith(status: RequestStatus.loading));
    final result = await _get(const NoParams());
    result.fold(
      (failure) {
        // Fon yangilanishida xato bo'lsa — eski ma'lumot ko'rinib turadi.
        if (event.silent && state.status == RequestStatus.success) return;
        emit(state.copyWith(status: RequestStatus.failure, error: failure.message));
      },
      (items) => emit(state.copyWith(status: RequestStatus.success, items: items)),
    );
    event.done?.complete();
  }


  Future<void> _onMarkedRead(NotificationsMarkedRead event, Emitter<NotificationsState> emit) async {
    emit(state.copyWith(items: [for (final n in state.items) n.markRead()]));
    await _markRead(const NoParams());
  }

  StreamSubscription<NotificationEntity>? _live;
  StreamSubscription<void>? _reconnect;

  /// Real vaqt: `notification.created` → [NotificationReceived]; qayta
  /// ulanganda ro'yxat jim qayta olinadi.
  void _onWatchStarted(NotificationsWatchStarted event, Emitter<NotificationsState> emit) {
    if (StaticMode.enabled) return;
    _live ??= _watch().listen(
      (n) {
        if (!isClosed) add(NotificationReceived(n));
      },
      onError: (_) {},
      onDone: () => _live = null,
    );
    _reconnect ??= _watchReconnect().listen((_) {
      if (!isClosed) add(const NotificationsStarted(silent: true));
    });
  }

  Future<void> _onWatchStopped(NotificationsWatchStopped event, Emitter<NotificationsState> emit) => _stop();

  Future<void> _stop() async {
    await _live?.cancel();
    await _reconnect?.cancel();
    _live = null;
    _reconnect = null;
  }

  @override
  Future<void> close() async {
    await _stop();
    return super.close();
  }
}
