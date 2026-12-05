import 'dart:async';

import '../../../../../src.dart';

part 'chat_event.dart';
part 'chat_state.dart';

/// Mijoz bilan chat (dizayn E3.8). Har bir chat sahifasi uchun alohida.
///
/// Real vaqt: `private-order.{id}` → `message.sent`, `messages.read` va
/// Pusher qayta ulanganda — xabarlar serverdan jim qayta olinadi.
/// Davriy so'rov yo'q.
@injectable
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetOrderChatUseCase _getChat;
  final SendChatMessageUseCase _send;
  final WatchChatUseCase _watchChat;
  final WatchRealtimeReconnectUseCase _watchReconnect;

  ChatBloc(this._getChat, this._send, this._watchChat, this._watchReconnect) : super(const ChatState()) {
    on<ChatOpened>(_onOpened);
    on<ChatMessageSent>(_onSent);
    on<ChatMessageRetried>(_onRetried);
    on<ChatRefreshed>(_onRefreshed);
  }

  StreamSubscription<String>? _live;
  StreamSubscription<void>? _reconnect;

  Future<void> _onOpened(ChatOpened event, Emitter<ChatState> emit) async {
    emit(state.copyWith(number: event.number, status: RequestStatus.loading));
    if (!StaticMode.enabled) {
      await _live?.cancel();
      await _reconnect?.cancel();
      _live = _watchChat(event.number).listen((_) => _refresh(), onError: (_) {});
      _reconnect = _watchReconnect().listen((_) => _refresh());
    }
    final result = await _getChat(event.number);
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (messages) => emit(state.copyWith(status: RequestStatus.success, messages: messages)),
    );
  }

  /// Telegram kabi: xabar darhol "yuborilmoqda" (soat) holatida ko'rinadi,
  /// javob kelgach serverdagi xabar bilan almashtiriladi; xato bo'lsa —
  /// "yuborilmadi" va xato matni.
  Future<void> _onSent(ChatMessageSent event, Emitter<ChatState> emit) async {
    final text = event.text.trim();
    final files = event.files.take(5).toList();
    if (text.isEmpty && files.isEmpty) return;
    final local = ChatMessageEntity(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      text: text,
      time: DateTime.now(),
      mine: true,
      sendStatus: ChatSendStatus.sending,
      // Rasmlar darhol (qurilmadagi fayldan) ko'rinadi.
      attachments: [for (final f in files) ChatAttachment(path: f)],
    );
    emit(state.copyWith(messages: [...state.messages, local]));
    await _deliver(local, emit);
  }

  Future<void> _onRetried(ChatMessageRetried event, Emitter<ChatState> emit) async {
    final index = state.messages.indexWhere((m) => m.id == event.id);
    if (index < 0) return;
    final message = state.messages[index].copyWith(sendStatus: ChatSendStatus.sending);
    emit(state.copyWith(messages: [...state.messages]..[index] = message));
    await _deliver(message, emit);
  }

  Future<void> _deliver(ChatMessageEntity local, Emitter<ChatState> emit) async {
    final result = await _send(SendChatMessageParams(
      number: state.number,
      text: local.text,
      clientId: local.id,
      files: [for (final a in local.attachments) if (!a.isNetwork) a.path],
    ));
    final index = state.messages.indexWhere((m) => m.id == local.id);
    if (index < 0) return;
    final messages = [...state.messages];
    result.fold(
      (failure) => messages[index] = local.copyWith(sendStatus: ChatSendStatus.failed, error: failure.message),
      // Server xabari, lekin ekrandagi kalit (clientId) o'zgarmaydi.
      (saved) {
        messages[index] = saved.copyWith(clientId: local.id);
        // Fon yangilanishi bu xabarni allaqachon qo'shgan bo'lsa — takrorini olib tashlaymiz.
        for (var i = messages.length - 1; i >= 0; i--) {
          if (i != index && messages[i].id == saved.id) messages.removeAt(i);
        }
      },
    );
    emit(state.copyWith(messages: messages));
  }

  /// Fon yangilanishi (chat ochiq paytda har necha soniyada): serverdagi
  /// ro'yxat olinadi, yuborilayotgan / yuborilmagan xabarlar oxirida qoladi.
  Future<void> _onRefreshed(ChatRefreshed event, Emitter<ChatState> emit) async {
    if (state.number.isEmpty || state.status != RequestStatus.success) return;
    final result = await _getChat(state.number);
    result.fold((_) {}, (server) {
      final clientIds = {
        for (final m in state.messages)
          if (m.clientId != null && m.sendStatus == ChatSendStatus.sent) m.id: m.clientId,
      };
      final serverKeys = {
        for (final m in server) ...[m.id, if (m.clientId != null) m.clientId!],
      };
      final pending = [
        for (final m in state.messages)
          if (m.sendStatus != ChatSendStatus.sent && !serverKeys.contains(m.id)) m,
      ];
      emit(state.copyWith(messages: [
        for (final m in server) clientIds.containsKey(m.id) ? m.copyWith(clientId: clientIds[m.id]) : m,
        ...pending,
      ]));
    });
  }

  void _refresh() {
    if (!isClosed) add(const ChatRefreshed());
  }

  @override
  Future<void> close() async {
    await _live?.cancel();
    await _reconnect?.cancel();
    return super.close();
  }
}
