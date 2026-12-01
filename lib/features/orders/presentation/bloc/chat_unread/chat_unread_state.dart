part of 'chat_unread_bloc.dart';

class ChatUnreadState extends Equatable {
  /// Buyurtma raqami → o'qilmaganlar soni.
  final Map<String, int> byChat;

  /// Hozir ochiq turgan chat (uning xabarlari sanalmaydi).
  final String? open;

  const ChatUnreadState({this.byChat = const {}, this.open});

  /// Jami o'qilmagan xabarlar.
  int get total => byChat.values.fold(0, (sum, n) => sum + n);

  ChatUnreadState copyWith({Map<String, int>? byChat}) =>
      ChatUnreadState(byChat: byChat ?? this.byChat, open: open);

  @override
  List<Object?> get props => [byChat, open];
}
