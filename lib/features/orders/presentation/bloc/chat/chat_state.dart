part of 'chat_bloc.dart';

class ChatState extends Equatable {
  final String number;
  final RequestStatus status;
  final List<ChatMessageEntity> messages;
  final String? error;

  const ChatState({
    this.number = '',
    this.status = RequestStatus.initial,
    this.messages = const [],
    this.error,
  });

  ChatState copyWith({
    String? number,
    RequestStatus? status,
    List<ChatMessageEntity>? messages,
    String? error,
  }) {
    return ChatState(
      number: number ?? this.number,
      status: status ?? this.status,
      messages: messages ?? this.messages,
      error: error,
    );
  }

  @override
  List<Object?> get props => [number, status, messages, error];
}
