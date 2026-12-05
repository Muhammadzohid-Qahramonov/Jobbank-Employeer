part of 'chat_bloc.dart';

sealed class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatOpened extends ChatEvent {
  final String number;

  const ChatOpened(this.number);

  @override
  List<Object?> get props => [number];
}

class ChatMessageSent extends ChatEvent {
  final String text;

  /// Rasmlar (qurilmadagi fayl yo'llari, ko'pi bilan 5 ta) — matnsiz ham bo'ladi.
  final List<String> files;

  const ChatMessageSent(this.text, {this.files = const []});

  @override
  List<Object?> get props => [text, files];
}

/// Yuborilmagan xabarni qayta yuborish.
class ChatMessageRetried extends ChatEvent {
  final String id;

  const ChatMessageRetried(this.id);

  @override
  List<Object?> get props => [id];
}

/// Chat ochiq paytdagi fon yangilanishi (yangi xabarlar).
class ChatRefreshed extends ChatEvent {
  const ChatRefreshed();
}
