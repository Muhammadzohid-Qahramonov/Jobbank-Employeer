import 'dart:async';

import '../../../../../src2.dart';
import '../../../../../src.dart';

part 'orders_event.dart';
part 'orders_state.dart';

/// Ustaning buyurtmalari — ilova darajasida (bosh sahifa, "Buyurtmalar" tabi,
/// tafsilot va yakunlash sahifalari bitta holatdan foydalanadi).
///
/// Real vaqt ([OrdersWatchStarted]): `private-provider.{user_id}` →
/// `order.offered`, `order.taken`, `order.updated` va Pusher qayta ulanganda
/// ro'yxat jim yangilanadi; [OrdersState.liveVersion] oshadi (bosh sahifa
/// ham shunga qarab yangilanadi).
@injectable
class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final GetOrdersUseCase _getOrders;
  final AcceptOrderUseCase _accept;
  final RejectOrderUseCase _reject;
  final StartOrderUseCase _start;
  final FinishOrderUseCase _finish;
  final WatchOrdersUseCase _watchOrders;
  final WatchRealtimeReconnectUseCase _watchReconnect;

  OrdersBloc(
    this._getOrders,
    this._accept,
    this._reject,
    this._start,
    this._finish,
    this._watchOrders,
    this._watchReconnect,
  ) : super(const OrdersState()) {
    on<OrdersWatchStarted>(_onWatchStarted);
    on<OrdersWatchStopped>(_onWatchStopped);
    on<_OrdersLiveChanged>(_onLiveChanged);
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
      (orders) {
        // Yangi tezkor takliflar (birinchi yuklanishda emas): vibratsiya va
        // ilova ichidagi xabar uchun.
        final known = {for (final o in state.orders) o.number};
        final fresh = state.status != RequestStatus.success
            ? const <String>[]
            : [
                for (final o in orders)
                  if (o.isQuick && o.status == OrderStatus.newRequest && !known.contains(o.number)) o.number,
              ];
        emit(state.copyWith(
          status: RequestStatus.success,
          orders: orders,
          offered: fresh.isEmpty ? null : fresh,
          offeredSeq: fresh.isEmpty ? null : state.offeredSeq + 1,
        ));
      },
    );
    refresh?.done?.complete();
  }

  Future<void> _onAccepted(OrderAccepted event, Emitter<OrdersState> emit) async {
    emit(state.copyWith(busyNumber: event.number));
    final result = await _accept(event.number);
    // `410` — tezkor taklif muddati o'tgan / boshqa ustaga ketgan: karta
    // ro'yxatlardan darhol yo'qoladi, keyin ro'yxat serverdan yangilanadi.
    final gone = result.fold((f) => f.isOfferGone ? f : null, (_) => null);
    if (gone != null) {
      final failure = gone;
      emit(state.copyWith(
        orders: [
          for (final o in state.orders)
            o.number == event.number ? o.copyWith(status: OrderStatus.cancelled) : o,
        ],
        error: failure.message,
        failure: failure,
      ));
      add(const OrdersRefreshed(silent: true));
      return;
    }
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

  StreamSubscription<String>? _live;
  StreamSubscription<void>? _reconnect;
  Timer? _debounce;

  void _onWatchStarted(OrdersWatchStarted event, Emitter<OrdersState> emit) {
    if (StaticMode.enabled) return;
    _live ??= _watchOrders().listen((_) => _schedule(), onError: (_) {}, onDone: () => _live = null);
    _reconnect ??= _watchReconnect().listen((_) => _schedule());
  }

  Future<void> _onWatchStopped(OrdersWatchStopped event, Emitter<OrdersState> emit) => _stop();

  Future<void> _stop() async {
    _debounce?.cancel();
    await _live?.cancel();
    await _reconnect?.cancel();
    _live = null;
    _reconnect = null;
  }

  /// Ketma-ket bir nechta hodisa — bitta so'rov.
  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!isClosed) add(const _OrdersLiveChanged());
    });
  }

  void _onLiveChanged(_OrdersLiveChanged event, Emitter<OrdersState> emit) {
    // Amal (busyNumber) va xato holati saqlanadi.
    emit(OrdersState(
      status: state.status,
      orders: state.orders,
      busyNumber: state.busyNumber,
      error: state.error,
      failure: state.failure,
      liveVersion: state.liveVersion + 1,
      offered: state.offered,
      offeredSeq: state.offeredSeq,
    ));
    add(const OrdersRefreshed(silent: true));
  }

  @override
  Future<void> close() async {
    await _stop();
    return super.close();
  }
}
