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
  Future<Either<Failure, ChatMessageEntity>> sendMessage(String number, String text) =>
      safeCall(() => _remote.sendMessage(number, text));
}
