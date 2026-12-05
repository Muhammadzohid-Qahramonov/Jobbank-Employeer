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

/// Chatga biriktirilgan rasm yoki video (mijoz ilovasidagi `ChatAttachment`
/// bilan bir xil): server `files[] {url|path, type, thumbnail_url, duration}`.
class ChatAttachment extends Equatable {
  /// To'liq URL yoki (yuborilayotgan xabarda) qurilmadagi fayl yo'li.
  final String path;
  final bool isVideo;

  /// Video muqovasi (`thumbnail_url`).
  final String? thumbnail;

  const ChatAttachment({required this.path, this.isVideo = false, this.thumbnail});

  bool get isNetwork => path.startsWith('http');

  /// Ro'yxatda ko'rsatiladigan rasm: video uchun muqova, rasm uchun o'zi.
  String? get preview => isVideo ? thumbnail : path;

  @override
  List<Object?> get props => [path, isVideo, thumbnail];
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

  /// Rasm / video (serverdan `files[]`, yuborilayotganda — qurilmadagi fayllar).
  final List<ChatAttachment> attachments;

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
    this.attachments = const [],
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
        attachments: attachments,
      );

  @override
  List<Object?> get props => [id, text, time, mine, event, sendStatus, read, error, clientId, attachments];
}
