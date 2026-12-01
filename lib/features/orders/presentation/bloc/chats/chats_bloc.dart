import 'dart:async';

import '../../../../../src.dart';

part 'chats_event.dart';
part 'chats_state.dart';

/// "Xabarlar" sahifasi — mijozlar bilan suhbatlar ro'yxati (`GET /user/chats`).
///
/// Real vaqt (Pusher): `private-user.{id}` (`chat.updated`, `message.sent`)
/// va yuqoridagi [_watchLimit] ta suhbatning `private-order.{id}`
/// (`message.sent`, `messages.read`) — yangi xabar yoki mijoz o'qigani darhol
/// ko'rinadi. Davriy so'rov yo'q: faqat hodisa kelganda va qayta ulanganda.
@injectable
class ChatsBloc extends Bloc<ChatsEvent, ChatsState> {
  final GetChatsUseCase _getChats;
  final DeleteChatUseCase _deleteChat;
  final WatchChatsUseCase _watchChats;
  final WatchRealtimeReconnectUseCase _watchReconnect;

  ChatsBloc(this._getChats, this._deleteChat, this._watchChats, this._watchReconnect)
      : super(const ChatsState()) {
    on<ChatsStarted>(_onStarted);
    on<ChatsSearchChanged>(_onSearchChanged);
    on<ChatDeleted>(_onDeleted);
  }

  /// Real vaqtda kuzatiladigan suhbatlar soni (yuqoridagilar).
  static const int _watchLimit = 15;

  StreamSubscription<String>? _live;
  StreamSubscription<void>? _reconnect;
  String _liveKey = '';
  Timer? _debounce;
  int _request = 0;

  Future<void> _onStarted(ChatsStarted event, Emitter<ChatsState> emit) async {
    if (!event.silent && state.threads.isEmpty) {
      emit(state.copyWith(status: RequestStatus.loading, error: null));
    }
    _reconnect ??= _watchReconnect().listen((_) => _schedule());
    final request = ++_request;
    final result = await _getChats(const NoParams());
    event.done?.complete();
    if (request != _request) return;
    result.fold(
      // Ro'yxat bor bo'lsa — yangilash xatosida eskisi qoladi.
      (failure) {
        if (state.threads.isNotEmpty) return;
        emit(state.copyWith(status: RequestStatus.failure, error: failure.message));
      },
      (threads) {
        emit(state.copyWith(status: RequestStatus.success, threads: threads, error: null));
        _watch(threads);
      },
    );
  }

  void _onSearchChanged(ChatsSearchChanged event, Emitter<ChatsState> emit) {
    emit(state.copyWith(query: event.query));
  }

  /// `DELETE /user/chats/{order_id}` — natija [ChatsState.deletion] da
  /// (sahifa toast ko'rsatadi).
  Future<void> _onDeleted(ChatDeleted event, Emitter<ChatsState> emit) async {
    final result = await _deleteChat(event.thread);
    result.fold(
      (failure) => emit(state.copyWith(deletion: ChatDeletion(error: failure.message))),
      (_) => emit(state.copyWith(
        threads: [for (final t in state.threads) if (t.orderNumber != event.thread.orderNumber) t],
        deletion: ChatDeletion(),
      )),
    );
  }

  /// Ro'yxatdagi yuqori suhbatlar o'zgarsa — obuna yangilanadi.
  void _watch(List<ChatThreadEntity> threads) {
    final numbers = [for (final t in threads.take(_watchLimit)) t.orderNumber];
    final key = numbers.join(',');
    if (_live != null && key == _liveKey) return;
    _liveKey = key;
    _live?.cancel();
    _live = _watchChats(numbers).listen((_) => _schedule(), onError: (_) {});
  }

  /// Bir nechta hodisa ketma-ket kelsa — bitta so'rov.
  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!isClosed) add(const ChatsStarted(silent: true));
    });
  }

  @override
  Future<void> close() async {
    _debounce?.cancel();
    await _live?.cancel();
    await _reconnect?.cancel();
    return super.close();
  }
}
