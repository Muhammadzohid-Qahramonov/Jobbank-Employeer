import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class OrdersRepository {
  /// Ustaning barcha buyurtmalari (yangi, faol, bajarilgan).
  Future<Either<Failure, List<OrderEntity>>> getOrders();

  /// Yangi so'rovni qabul qilish.
  Future<Either<Failure, OrderEntity>> accept(String number);

  /// Yangi so'rovni rad etish (sabab bilan).
  Future<Either<Failure, OrderEntity>> reject(String number, String reason);

  /// Ishni boshlash.
  Future<Either<Failure, OrderEntity>> start(String number);

  /// Ishni yakunlash (yakuniy summa va izoh bilan).
  Future<Either<Failure, OrderEntity>> finish(
    String number, {
    required int amount,
    String? priceNote,
    String? comment,
  });

  /// Mijoz bilan yozishma.
  Future<Either<Failure, List<ChatMessageEntity>>> getChat(String number);

  Future<Either<Failure, ChatMessageEntity>> sendMessage(String number, String text, {String? clientId});

  /// Suhbatlar ro'yxati (`GET /user/chats`).
  Future<Either<Failure, List<ChatThreadEntity>>> getChats();

  Future<Either<Failure, Unit>> deleteChat(String number);
}
