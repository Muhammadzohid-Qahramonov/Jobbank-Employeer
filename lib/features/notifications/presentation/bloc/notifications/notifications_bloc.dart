import 'dart:async';

import '../../../../../src.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// Bildirishnomalar — ilova darajasida (bosh sahifadagi 🔔 soni va
/// "Bildirishnomalar" sahifasi).
///
/// * Ro'yxat `GET /provider/notifications` dan; 🔔 soni serverdagi
///   `unread_count` bo'yicha (1-sahifadan tashqaridagilar ham).
/// * Real vaqt (`private-provider.{id}`): `notification.created` — ro'yxat
///   boshiga qo'shiladi, `notification.updated` — o'rnida yangilanadi.
/// * Ilova ochiq paytdagi push ([PushListener]) — `notification_id` li
///   bildirishnoma ro'yxatda bo'lmasa boshiga qo'shiladi (push va Pusher
///   ikkalasi kelsa ham bir marta sanaladi).
/// * Bildirishnoma yoki push bosilganda — [NotificationRead]: darhol
///   o'qilgan, so'ng serverga (`POST .../{id}/read`).
@injectable
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final GetNotificationsUseCase _get;
  final MarkNotificationsReadUseCase _markAll;
  final MarkNotificationReadUseCase _markOne;
  final WatchNotificationsUseCase _watch;
  final WatchRealtimeReconnectUseCase _watchReconnect;

  NotificationsBloc(this._get, this._markAll, this._markOne, this._watch, this._watchReconnect)
      : super(const NotificationsState()) {
    on<NotificationsWatchStarted>(_onWatchStarted);
    on<NotificationsWatchStopped>(_onWatchStopped);
    on<NotificationsStarted>(_onStarted);
    on<NotificationsMarkedRead>(_onMarkedRead);
    on<NotificationRead>(_onRead);
    on<NotificationReceived>(_onReceived);
  }

  static int _clamp(int value) => value < 0 ? 0 : value;

  /// Yangi — ro'yxat boshiga, bor bo'lsa — o'rnida yangilanadi
  /// ([NotificationReceived.replace]). Keyingi `GET` javobi ro'yxatni
  /// butunlay almashtiradi — server haqiqat.
  void _onReceived(NotificationReceived event, Emitter<NotificationsState> emit) {
    final item = event.notification;
    if (item.id.isEmpty) return;
    final index = state.items.indexWhere((n) => n.id == item.id);
    final status = state.status == RequestStatus.initial ? RequestStatus.success : state.status;
    if (index < 0) {
      emit(state.copyWith(
        status: status,
        items: [item, ...state.items],
        unread: event.unreadCount ?? state.unread + (item.read ? 0 : 1),
        arrived: state.arrived + (item.read ? 0 : 1),
      ));
      return;
    }
    if (!event.replace) {
      if (event.unreadCount != null) emit(state.copyWith(status: status, unread: event.unreadCount));
      return;
    }
    final before = state.items[index];
    final items = List.of(state.items)..[index] = item;
    final delta = before.read == item.read ? 0 : (item.read ? -1 : 1);
    emit(state.copyWith(
      status: status,
      items: items,
      unread: event.unreadCount ?? _clamp(state.unread + delta),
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
      (page) => emit(state.copyWith(status: RequestStatus.success, items: page.items, unread: page.unreadCount)),
    );
    event.done?.complete();
  }

  /// Optimistik: darhol o'qilgan, so'ng serverga. Xatoda keyingi
  /// yuklanishda server holati qaytadi.
  Future<void> _onMarkedRead(NotificationsMarkedRead event, Emitter<NotificationsState> emit) async {
    if (state.unreadCount == 0 && state.items.every((n) => n.read)) return;
    emit(state.copyWith(items: [for (final n in state.items) n.markRead()], unread: 0));
    await _markAll(const NoParams());
  }

  Future<void> _onRead(NotificationRead event, Emitter<NotificationsState> emit) async {
    final id = event.id;
    if (id.isEmpty) return;
    final index = state.items.indexWhere((n) => n.id == id);
    if (index < 0) {
      // Ro'yxatda hali yo'q (masalan yopiq ilovada push bosildi) — serverda
      // o'qilgan qilinadi, so'ng ro'yxat va son serverdan qayta olinadi.
      await _markOne(id);
      if (!isClosed) add(const NotificationsStarted(silent: true));
      return;
    }
    if (state.items[index].read) return;
    final items = List.of(state.items)..[index] = state.items[index].markRead();
    emit(state.copyWith(items: items, unread: _clamp(state.unread - 1)));
    await _markOne(id);
  }

  StreamSubscription<NotificationLiveEvent>? _live;
  StreamSubscription<void>? _reconnect;

  /// Real vaqt: `notification.created` / `notification.updated` →
  /// [NotificationReceived]; qayta ulanganda ro'yxat jim qayta olinadi.
  void _onWatchStarted(NotificationsWatchStarted event, Emitter<NotificationsState> emit) {
    if (StaticMode.enabled) return;
    _live ??= _watch().listen(
      (e) {
        if (!isClosed) add(NotificationReceived(e.item, unreadCount: e.unreadCount));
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
