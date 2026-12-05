import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: OrdersRepository)
class OrdersRepositoryImpl implements OrdersRepository {
  final OrdersRemoteDataSource _remote;

  OrdersRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, List<OrderEntity>>> getOrders() => safeCall(_remote.getOrders);

  @override
  Future<Either<Failure, OrderEntity>> accept(String number) =>
      safeCall(() => _remote.accept(number));

  @override
  Future<Either<Failure, OrderEntity>> reject(String number, String reason) =>
      safeCall(() => _remote.reject(number, reason));

  @override
  Future<Either<Failure, OrderEntity>> start(String number) =>
      safeCall(() => _remote.start(number));

  @override
  Future<Either<Failure, OrderEntity>> finish(
    String number, {
    required int amount,
    String? priceNote,
    String? comment,
  }) =>
      safeCall(
        () => _remote.finish(number, amount: amount, priceNote: priceNote, comment: comment),
      );

  @override
  Future<Either<Failure, List<ChatMessageEntity>>> getChat(String number) =>
      safeCall(() => _remote.getChat(number));

  @override
  Future<Either<Failure, ChatMessageEntity>> sendMessage(
    String number,
    String text, {
    String? clientId,
    List<String> files = const [],
  }) =>
      safeCall(() => _remote.sendMessage(number, text, clientId: clientId, files: files));

  @override
  /// "O'chirilgan" suhbatlar ([HiddenChats]) — yangi xabar kelguncha
  /// ro'yxatga ham, o'qilmaganlar soniga ham kirmaydi.
  Future<Either<Failure, List<ChatThreadEntity>>> getChats() => safeCall(() async {
        final threads = await _remote.getChats();
        final hidden = HiddenChats.load();
        return [for (final t in threads) if (!hidden.hides(t)) t];
      });

  @override
  Stream<String> watchChat(String number) => _remote.watchChat(number);

  @override
  Stream<String> watchChats(Iterable<String> numbers) => _remote.watchChats(numbers);

  @override
  Stream<String> watchOrders() => _remote.watchOrders();

  @override
  Stream<void> watchReconnected() => _remote.watchReconnected();

  @override
  /// `DELETE /user/chats/{order_id}` + lokal belgi (server javobi kechiksa
  /// ham ro'yxatda qayta chiqmasligi uchun).
  Future<Either<Failure, Unit>> deleteChat(ChatThreadEntity thread) => safeCall(() async {
        await _remote.deleteChat(thread.orderNumber);
        await HiddenChats.hide(thread);
        return unit;
      });
}
