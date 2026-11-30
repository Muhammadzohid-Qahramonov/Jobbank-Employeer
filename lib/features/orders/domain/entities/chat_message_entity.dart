import '../../../../src.dart';

/// Chatdagi tizim xabari turi (markazdagi kulrang yozuv).
enum ChatSystemEvent {
  /// "Bugun · Buyurtma sizga biriktirildi 14:55".
  assigned,

  /// "Ish boshlandi · 15:20".
  started,
}

/// Yuborilgan xabar holati (Telegram'dagi kabi).
enum ChatSendStatus {
  /// Serverda saqlangan.
  sent,

  /// Yuborilmoqda — soat belgisi.
  sending,

  /// Yuborilmadi — ostida xato va "Qayta yuborish".
  failed,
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

  /// Faqat ustaning o'z xabarlari uchun ma'noli.
  final ChatSendStatus sendStatus;

  /// Mijoz o'qigan (`is_read`) — ustaning xabarida ikkita belgi (✓✓).
  final bool read;

  /// [ChatSendStatus.failed] bo'lsa — server / tarmoq xatosi matni.
  final String? error;

  /// Ilovada yaratilgan vaqtinchalik ID (`client_id`). Server xabari bilan
  /// almashtirilganda ham saqlanadi — ekranda xabar qayta "uchib kirmasligi"
  /// uchun ([viewKey]).
  final String? clientId;

  const ChatMessageEntity({
    required this.id,
    required this.time,
    this.text = '',
    this.mine = false,
    this.event,
    this.sendStatus = ChatSendStatus.sent,
    this.read = false,
    this.error,
    this.clientId,
  });

  /// Ekrandagi barqaror kalit (animatsiya va holat uchun).
  String get viewKey => clientId ?? id;

  bool get isSystem => event != null;

  ChatMessageEntity copyWith({ChatSendStatus? sendStatus, String? error, String? clientId}) => ChatMessageEntity(
        id: id,
        time: time,
        text: text,
        mine: mine,
        event: event,
        sendStatus: sendStatus ?? this.sendStatus,
        read: read,
        error: error,
        clientId: clientId ?? this.clientId,
      );

  @override
  List<Object?> get props => [id, text, time, mine, event, sendStatus, read, error, clientId];
}
