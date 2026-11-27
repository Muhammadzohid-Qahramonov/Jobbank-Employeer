import '../../../../../src.dart';

part 'chat_event.dart';
part 'chat_state.dart';

/// Mijoz bilan chat (dizayn E3.8). Har bir chat sahifasi uchun alohida.
@injectable
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetOrderChatUseCase _getChat;
  final SendChatMessageUseCase _send;

  ChatBloc(this._getChat, this._send) : super(const ChatState()) {
    on<ChatOpened>(_onOpened);
    on<ChatMessageSent>(_onSent);
  }

  Future<void> _onOpened(ChatOpened event, Emitter<ChatState> emit) async {
    emit(state.copyWith(number: event.number, status: RequestStatus.loading));
    final result = await _getChat(event.number);
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (messages) => emit(state.copyWith(status: RequestStatus.success, messages: messages)),
    );
  }

  Future<void> _onSent(ChatMessageSent event, Emitter<ChatState> emit) async {
    final text = event.text.trim();
    if (text.isEmpty) return;
    final result = await _send(SendChatMessageParams(number: state.number, text: text));
    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (message) => emit(state.copyWith(messages: [...state.messages, message])),
    );
  }
}
