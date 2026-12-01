import 'dart:async';

import '../../../../../src.dart';

part 'chat_unread_event.dart';
part 'chat_unread_state.dart';

/// Chatdagi o'qilmagan xabarlar soni — ilova darajasida. Buyurtmalar
/// sahifasining AppBar'idagi chat tugmasi va pastki menyudagi "Buyurtmalar"
/// tabi [ChatUnreadState.total] ni ko'rsatadi.
///
/// Bitta manba: `GET /user/chats` dagi `unread_count` lar (Xabarlar
/// ro'yxatidagi raqamlar bilan bir xil). Yangilanadi:
/// * real vaqtda — `private-user.{id}` (`chat.updated`, `message.sent`);
/// * Pusher qayta ulanganda, ilova fondan qaytganda, "Buyurtmalar" ochilganda;
/// * Xabarlar ro'yxati yuklanganda ([ChatUnreadThreadsLoaded]);
/// * chat ochilganda/yopilganda ([ChatUnreadChatOpened] / [ChatUnreadChatClosed]).
@injectable
class ChatUnreadBloc extends Bloc<ChatUnreadEvent, ChatUnreadState> {
  final GetChatsUseCase _getChats;
  final WatchChatsUseCase _watchChats;
  final WatchRealtimeReconnectUseCase _watchReconnect;

  ChatUnreadBloc(this._getChats, this._watchChats, this._watchReconnect) : super(const ChatUnreadState()) {
    on<ChatUnreadRefreshed>(_onRefreshed);
    on<ChatUnreadThreadsLoaded>(_onThreadsLoaded);
    on<ChatUnreadChatOpened>(_onChatOpened);
    on<ChatUnreadChatClosed>(_onChatClosed);
    on<ChatUnreadWatchStarted>(_onWatchStarted);
    on<ChatUnreadWatchStopped>(_onWatchStopped);
  }

  StreamSubscription<String>? _live;
  StreamSubscription<void>? _reconnect;
  Timer? _debounce;

  /// Bir vaqtda bir nechta so'rov ketsa — faqat oxirgisining javobi olinadi
  /// (eski javob kechikib kelib, yangi sonni bosib ketmasin).
  int _request = 0;

  Future<void> _onRefreshed(ChatUnreadRefreshed event, Emitter<ChatUnreadState> emit) async {
    if (StaticMode.enabled) return;
    final request = ++_request;
    final result = await _getChats(const NoParams());
    if (request != _request) return;
    result.fold((_) {}, (threads) => _apply(threads, emit));
  }

  void _onThreadsLoaded(ChatUnreadThreadsLoaded event, Emitter<ChatUnreadState> emit) {
    // Ro'yxat sahifasining javobi eng yangisi — kutilayotgan so'rov bekor.
    _request++;
    _apply(event.threads, emit);
  }

  void _apply(List<ChatThreadEntity> threads, Emitter<ChatUnreadState> emit) {
    final open = state.open;
    final byChat = {for (final t in threads) t.orderNumber: t.orderNumber == open ? 0 : t.unread};
    emit(state.copyWith(byChat: byChat));
    if (kDebugMode) {
      final parts = [for (final e in byChat.entries) if (e.value > 0) '${e.key}:${e.value}'];
      debugPrint('[chat-unread] jami ${state.total}${parts.isEmpty ? '' : ' — ${parts.join(', ')}'}');
    }
  }

  /// Chat ochiq turganda uning xabarlari sanalmaydi (ko'rinib turibdi).
  void _onChatOpened(ChatUnreadChatOpened event, Emitter<ChatUnreadState> emit) {
    emit(ChatUnreadState(
      byChat: {...state.byChat, event.number: 0},
      open: event.number,
    ));
  }

  /// Chat yopildi — son serverdan qayta olinadi ("o'qildi" allaqachon yuborilgan).
  void _onChatClosed(ChatUnreadChatClosed event, Emitter<ChatUnreadState> emit) {
    if (state.open == event.number) emit(ChatUnreadState(byChat: state.byChat));
    add(const ChatUnreadRefreshed());
  }

  void _onWatchStarted(ChatUnreadWatchStarted event, Emitter<ChatUnreadState> emit) {
    if (StaticMode.enabled) return;
    _live ??= _watchChats(const []).listen((_) => _schedule(), onError: (_) {}, onDone: () => _live = null);
    _reconnect ??= _watchReconnect().listen((_) => _schedule());
  }

  Future<void> _onWatchStopped(ChatUnreadWatchStopped event, Emitter<ChatUnreadState> emit) => _stop();

  Future<void> _stop() async {
    _debounce?.cancel();
    await _live?.cancel();
    await _reconnect?.cancel();
    _live = null;
    _reconnect = null;
  }

  /// Bir nechta hodisa ketma-ket kelsa — bitta so'rov.
  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!isClosed) add(const ChatUnreadRefreshed());
    });
  }

  @override
  Future<void> close() async {
    await _stop();
    return super.close();
  }
}
