import '../../../../src.dart';

/// Suhbatlar ro'yxatidagi bitta suhbat (buyurtma bo'yicha mijoz bilan).
class ChatThreadEntity extends Equatable {
  final String orderNumber;
  final String clientName;

  /// Mijozning profil rasmi va ID si.
  final String? clientAvatar;
  final int? clientId;
  final String serviceTitle;
  final String lastMessage;

  /// Oxirgi xabar faqat rasm / fayl.
  final bool lastHasMedia;

  /// Oxirgi xabarni usta yozgan.
  final bool lastFromMe;

  /// Ustaning oxirgi xabarini mijoz o'qigan (✓✓).
  final bool lastRead;
  final DateTime lastAt;

  /// O'qilmagan xabarlar soni.
  final int unread;

  const ChatThreadEntity({
    required this.orderNumber,
    required this.clientName,
    required this.serviceTitle,
    required this.lastMessage,
    required this.lastAt,
    this.clientAvatar,
    this.clientId,
    this.lastHasMedia = false,
    this.lastFromMe = false,
    this.lastRead = false,
    this.unread = 0,
  });

  @override
  List<Object?> get props => [orderNumber, clientName, clientAvatar, clientId, serviceTitle, lastMessage, lastHasMedia, lastFromMe, lastRead, lastAt, unread];
}
