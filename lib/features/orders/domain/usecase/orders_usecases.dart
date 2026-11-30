import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetOrdersUseCase extends BaseUseCase<List<OrderEntity>, NoParams> {
  final OrdersRepository _repository;

  GetOrdersUseCase(this._repository);

  @override
  Future<Either<Failure, List<OrderEntity>>> call(NoParams params) => _repository.getOrders();
}

@lazySingleton
class AcceptOrderUseCase extends BaseUseCase<OrderEntity, String> {
  final OrdersRepository _repository;

  AcceptOrderUseCase(this._repository);

  @override
  Future<Either<Failure, OrderEntity>> call(String number) => _repository.accept(number);
}

class RejectOrderParams extends Equatable {
  final String number;
  final String reason;

  const RejectOrderParams({required this.number, required this.reason});

  @override
  List<Object?> get props => [number, reason];
}

@lazySingleton
class RejectOrderUseCase extends BaseUseCase<OrderEntity, RejectOrderParams> {
  final OrdersRepository _repository;

  RejectOrderUseCase(this._repository);

  @override
  Future<Either<Failure, OrderEntity>> call(RejectOrderParams params) =>
      _repository.reject(params.number, params.reason);
}

@lazySingleton
class StartOrderUseCase extends BaseUseCase<OrderEntity, String> {
  final OrdersRepository _repository;

  StartOrderUseCase(this._repository);

  @override
  Future<Either<Failure, OrderEntity>> call(String number) => _repository.start(number);
}

class FinishOrderParams extends Equatable {
  final String number;
  final int amount;
  final String? priceNote;
  final String? comment;

  const FinishOrderParams({
    required this.number,
    required this.amount,
    this.priceNote,
    this.comment,
  });

  @override
  List<Object?> get props => [number, amount, priceNote, comment];
}

@lazySingleton
class FinishOrderUseCase extends BaseUseCase<OrderEntity, FinishOrderParams> {
  final OrdersRepository _repository;

  FinishOrderUseCase(this._repository);

  @override
  Future<Either<Failure, OrderEntity>> call(FinishOrderParams params) => _repository.finish(
        params.number,
        amount: params.amount,
        priceNote: params.priceNote,
        comment: params.comment,
      );
}

@lazySingleton
class GetOrderChatUseCase extends BaseUseCase<List<ChatMessageEntity>, String> {
  final OrdersRepository _repository;

  GetOrderChatUseCase(this._repository);

  @override
  Future<Either<Failure, List<ChatMessageEntity>>> call(String number) =>
      _repository.getChat(number);
}

class SendChatMessageParams extends Equatable {
  final String number;
  final String text;

  /// Ilova yaratgan vaqtinchalik ID (`client_id`) — qayta yuborishda takror
  /// xabar yaratilmasligi uchun.
  final String? clientId;

  const SendChatMessageParams({required this.number, required this.text, this.clientId});

  @override
  List<Object?> get props => [number, text, clientId];
}

@lazySingleton
class SendChatMessageUseCase extends BaseUseCase<ChatMessageEntity, SendChatMessageParams> {
  final OrdersRepository _repository;

  SendChatMessageUseCase(this._repository);

  @override
  Future<Either<Failure, ChatMessageEntity>> call(SendChatMessageParams params) =>
      _repository.sendMessage(params.number, params.text, clientId: params.clientId);
}
