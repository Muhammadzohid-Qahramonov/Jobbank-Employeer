import 'dart:async';

import '../../../../../src.dart';

part 'push_event.dart';
part 'push_state.dart';

/// Push-bildirishnomalar (FCM) — ilova darajasida.
///
/// [PushStarted] (kirgandan keyin): Firebase tinglovchilari ulanadi, ruxsat
/// so'raladi va FCM token backendga yuboriladi (`POST /auth/device-token`).
///
/// Push kelganda bloc nima qilish kerakligini hal qiladi va bir martalik
/// [PushState.effect] chiqaradi; [PushListener] uni bajaradi:
/// * ilova ochiq — [PushArrived]: bildirishnoma ro'yxatga qo'shiladi
///   (`notification_id` bo'yicha bir marta; 🔔 soni +1), tegishli ma'lumot
///   yangilanadi va ekran tepasida [PushBanner] ko'rsatiladi;
/// * push (yoki banner) bosildi — [PushOpened]: bildirishnoma o'qilgan
///   bo'ladi va `data.type` bo'yicha sahifa ochiladi ([NotificationLinks]).
@injectable
class PushBloc extends Bloc<PushEvent, PushState> {
  final PushService _push;

  PushBloc(this._push) : super(const PushState()) {
    on<PushStarted>(_onStarted);
    on<_PushForeground>(_onForeground);
    on<PushTapped>(_onTapped);
  }

  StreamSubscription<PushMessage>? _foregroundSub;
  StreamSubscription<Map<String, dynamic>>? _openedSub;

  Future<void> _onStarted(PushStarted event, Emitter<PushState> emit) async {
    if (StaticMode.enabled) return;
    _foregroundSub ??= _push.foreground.listen((m) {
      if (!isClosed) add(_PushForeground(m));
    });
    _openedSub ??= _push.opened.listen((data) {
      if (!isClosed) add(PushTapped(data));
    });
    await _push.start();
    // Yopiq ilovani ochgan push — sahifasi endi (kirgandan keyin) ochiladi.
    final initial = _push.takeInitialOpened();
    if (initial != null && !isClosed) add(PushTapped(initial));
    await _push.syncToken();
  }

  void _onForeground(_PushForeground event, Emitter<PushState> emit) {
    final message = event.message;
    final data = message.data;
    final type = NotificationLinks.typeOf(data);
    final number = NotificationLinks.orderNumberOf(data);
    final isChat = type == 'chat_message';
    var title = (message.title ?? '').trim();
    final body = (message.body ?? '').trim();
    // Chat: sarlavhada yuboruvchining ismi (push'da bo'lsa).
    final sender = jsonStringOrNull(data['sender_name'])?.trim() ?? '';
    if (isChat && sender.isNotEmpty) title = sender;
    final notificationId = jsonStringOrNull(data['notification_id']);
    emit(PushState(
      effect: PushArrived(
        notification: notificationId == null || notificationId.isEmpty
            ? null
            : NotificationEntity(
                id: notificationId,
                type: notificationTypeFromApi(type),
                kind: type,
                title: title,
                body: body,
                date: DateTime.now(),
                orderNumber: number,
                rating: jsonIntOrNull(data['rating']),
              ),
        type: type,
        data: data,
        title: title,
        body: body,
        imageUrl: _url(data['sender_avatar'] ?? data['image'] ?? data['client_avatar']),
        chatNumber: isChat ? number : null,
        refreshOrders: _orderTypes.contains(type),
        refreshChats: isChat,
      ),
    ));
  }

  void _onTapped(PushTapped event, Emitter<PushState> emit) {
    final data = event.data;
    final type = NotificationLinks.typeOf(data);
    final link = NotificationLinks.fromPush(data);
    final id = jsonStringOrNull(data['notification_id']);
    emit(PushState(
      effect: PushOpened(
        location: link.location,
        replace: link.replace,
        notificationId: id == null || id.isEmpty ? null : id,
        refreshOrders: _orderTypes.contains(type),
        refreshChats: type == 'chat_message',
      ),
    ));
  }

  /// Buyurtmalar ro'yxatiga ta'sir qiladigan turlar (`order_taken` — tezkor
  /// arizani boshqa usta oldi, jim push).
  static const _orderTypes = {
    'new_order',
    'quick_order',
    'tezkor_order',
    'order_status',
    'order_cancelled',
    'order_taken',
  };

  static String? _url(dynamic value) {
    final raw = jsonStringOrNull(value)?.trim();
    return raw == null || raw.isEmpty ? null : ApiConst.imageUrl(raw);
  }

  @override
  Future<void> close() async {
    await _foregroundSub?.cancel();
    await _openedSub?.cancel();
    return super.close();
  }
}
