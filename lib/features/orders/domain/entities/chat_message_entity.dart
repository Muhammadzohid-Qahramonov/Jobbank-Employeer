import '../../../../src.dart';

/// Chatdagi tizim xabari turi (markazdagi kulrang yozuv).
enum ChatSystemEvent {
  /// "Bugun · Buyurtma sizga biriktirildi 14:55".
  assigned,

  /// "Ish boshlandi · 15:20".
  started,
}

/// Mijoz bilan chatdagi xabar (dizayn E3.8).
class ChatMessageEntity extends Equatable {
  final String id;
  final String text;
  final DateTime time;

  /// `true` — usta yozgan (o'ngda, ko'k).
  final bool mine;

  /// Berilsa — tizim xabari.
  final ChatSystemEvent? event;

  const ChatMessageEntity({
    required this.id,
    required this.time,
    this.text = '',
    this.mine = false,
    this.event,
  });

  bool get isSystem => event != null;

  @override
  List<Object?> get props => [id, text, time, mine, event];
}
