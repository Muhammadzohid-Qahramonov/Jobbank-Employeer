part of 'chats_bloc.dart';

sealed class ChatsEvent extends Equatable {
  const ChatsEvent();

  @override
  List<Object?> get props => [];
}

/// Ro'yxatni yuklash / yangilash.
class ChatsStarted extends ChatsEvent {
  /// `true` — fon yangilanishi: yuklanish ko'rsatilmaydi, eski ro'yxat qoladi.
  final bool silent;

  /// Pull-to-refresh tugaganini bildiradi.
  final RefreshSignal? done;

  const ChatsStarted({this.silent = false, this.done});

  @override
  List<Object?> get props => [silent, done];
}

/// Mijoz ismi bo'yicha qidirish.
class ChatsSearchChanged extends ChatsEvent {
  final String query;

  const ChatsSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

/// Suhbatni ro'yxatdan o'chirish (faqat o'zim uchun).
class ChatDeleted extends ChatsEvent {
  final ChatThreadEntity thread;

  const ChatDeleted(this.thread);

  @override
  List<Object?> get props => [thread];
}
