import '../../../../../src2.dart';
import '../../../../../src.dart';

part 'orders_event.dart';
part 'orders_state.dart';

/// Ustaning buyurtmalari — ilova darajasida (bosh sahifa, "Buyurtmalar" tabi,
/// tafsilot va yakunlash sahifalari bitta holatdan foydalanadi).
@injectable
class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final GetOrdersUseCase _getOrders;
  final AcceptOrderUseCase _accept;
  final RejectOrderUseCase _reject;
  final StartOrderUseCase _start;
  final FinishOrderUseCase _finish;

  OrdersBloc(this._getOrders, this._accept, this._reject, this._start, this._finish)
      : super(const OrdersState()) {
    on<OrdersLoaded>(_onLoad);
    on<OrdersRefreshed>(_onLoad);
    on<OrderAccepted>(_onAccepted);
    on<OrderRejected>(_onRejected);
    on<OrderWorkStarted>(_onWorkStarted);
    on<OrderFinished>(_onFinished);
    on<OrderExpired>(_onExpired);
    on<OrderCancelled>(_onCancelled);
  }

  Future<void> _onLoad(OrdersEvent event, Emitter<OrdersState> emit) async {
    final refresh = event is OrdersRefreshed ? event : null;
    final silent = refresh?.silent ?? false;
    if (state.orders.isEmpty && !silent) emit(state.copyWith(status: RequestStatus.loading));
    final result = await _getOrders(const NoParams());
    result.fold(
      (failure) {
        // Fon yangilanishida xato bo'lsa — eski ro'yxat qoladi.
        if (silent && state.status == RequestStatus.success) return;
        emit(state.copyWith(status: RequestStatus.failure, error: failure.message));
      },
      (orders) => emit(state.copyWith(status: RequestStatus.success, orders: orders)),
    );
    refresh?.done?.complete();
  }

  Future<void> _onAccepted(OrderAccepted event, Emitter<OrdersState> emit) async {
    emit(state.copyWith(busyNumber: event.number));
    final result = await _accept(event.number);
    _apply(result, emit);
  }

  Future<void> _onRejected(OrderRejected event, Emitter<OrdersState> emit) async {
    emit(state.copyWith(busyNumber: event.number));
    final result =
        await _reject(RejectOrderParams(number: event.number, reason: event.reason));
    _apply(result, emit);
  }

  Future<void> _onWorkStarted(OrderWorkStarted event, Emitter<OrdersState> emit) async {
    emit(state.copyWith(busyNumber: event.number));
    final result = await _start(event.number);
    _apply(result, emit);
  }

  Future<void> _onFinished(OrderFinished event, Emitter<OrdersState> emit) async {
    emit(state.copyWith(busyNumber: event.number));
    final result = await _finish(FinishOrderParams(
      number: event.number,
      amount: event.amount,
      priceNote: event.priceNote,
      comment: event.comment,
    ));
    _apply(result, emit);
  }

  Future<void> _onExpired(OrderExpired event, Emitter<OrdersState> emit) async {
    // API: server o'zi so'rovni boshqa ustaga o'tkazadi — bu yerda faqat
    // ro'yxatni yangilash kifoya (masalan, `_getOrders`).
    final result = await _reject(RejectOrderParams(number: event.number, reason: 'timeout'));
    _apply(result, emit);
  }

  Future<void> _onCancelled(OrderCancelled event, Emitter<OrdersState> emit) async {
    emit(state.copyWith(busyNumber: event.number));
    // API: alohida endpoint — await _dio.post(ApiConst.cancelOrder(number), data: {'reason': reason});
    final result =
        await _reject(RejectOrderParams(number: event.number, reason: event.reason));
    _apply(result, emit);
  }

  void _apply(Either<Failure, OrderEntity> result, Emitter<OrdersState> emit) {
    result.fold(
      (failure) => emit(state.copyWith(error: failure.message, failure: failure)),
      (order) => emit(state.copyWith(
        orders: [for (final o in state.orders) o.number == order.number ? order : o],
      )),
    );
  }
}
