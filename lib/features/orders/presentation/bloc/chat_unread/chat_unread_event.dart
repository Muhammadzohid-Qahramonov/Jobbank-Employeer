part of 'chat_unread_bloc.dart';

sealed class ChatUnreadEvent extends Equatable {
  const ChatUnreadEvent();

  @override
  List<Object?> get props => [];
}

/// Serverdan qayta hisoblash (`GET /user/chats`).
class ChatUnreadRefreshed extends ChatUnreadEvent {
  const ChatUnreadRefreshed();
}

/// Xabarlar ro'yxati yuklandi — son ro'yxat bilan bir xil bo'ladi.
class ChatUnreadThreadsLoaded extends ChatUnreadEvent {
  final List<ChatThreadEntity> threads;

  const ChatUnreadThreadsLoaded(this.threads);

  @override
  List<Object?> get props => [threads];
}

/// Chat sahifasi ochildi.
class ChatUnreadChatOpened extends ChatUnreadEvent {
  final String number;

  const ChatUnreadChatOpened(this.number);

  @override
  List<Object?> get props => [number];
}

/// Chat sahifasi yopildi.
class ChatUnreadChatClosed extends ChatUnreadEvent {
  final String number;

  const ChatUnreadChatClosed(this.number);

  @override
  List<Object?> get props => [number];
}

/// Real vaqt tinglash (ilova oldinda bo'lganda).
class ChatUnreadWatchStarted extends ChatUnreadEvent {
  const ChatUnreadWatchStarted();
}

/// Ilova fonga o'tdi / chiqildi — tinglash to'xtaydi.
class ChatUnreadWatchStopped extends ChatUnreadEvent {
  const ChatUnreadWatchStopped();
}
