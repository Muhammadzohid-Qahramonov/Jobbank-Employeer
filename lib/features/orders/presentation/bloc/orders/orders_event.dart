part of 'orders_bloc.dart';

sealed class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

/// Ilova ishga tushganda.
class OrdersLoaded extends OrdersEvent {
  const OrdersLoaded();
}

class OrdersRefreshed extends OrdersEvent {
  /// `true` — fon yangilanishi: skelet/xato ko'rsatilmaydi, eski ma'lumot qoladi.
  final bool silent;

  /// Pull-to-refresh tugaganini bildiradi.
  final RefreshSignal? done;

  const OrdersRefreshed({this.silent = false, this.done});
}

class OrderAccepted extends OrdersEvent {
  final String number;

  const OrderAccepted(this.number);

  @override
  List<Object?> get props => [number];
}

class OrderRejected extends OrdersEvent {
  final String number;
  final String reason;

  const OrderRejected(this.number, this.reason);

  @override
  List<Object?> get props => [number, reason];
}

class OrderWorkStarted extends OrdersEvent {
  final String number;

  const OrderWorkStarted(this.number);

  @override
  List<Object?> get props => [number];
}

class OrderFinished extends OrdersEvent {
  final String number;
  final int amount;
  final String? priceNote;
  final String? comment;

  const OrderFinished(this.number, {required this.amount, this.priceNote, this.comment});

  @override
  List<Object?> get props => [number, amount, priceNote, comment];
}

/// Tezkor so'rovga javob berish vaqti tugadi — so'rov boshqa ustaga o'tadi.
class OrderExpired extends OrdersEvent {
  final String number;

  const OrderExpired(this.number);

  @override
  List<Object?> get props => [number];
}

/// Usta biriktirilgan buyurtmani bekor qildi (dizayn E10.4).
class OrderCancelled extends OrdersEvent {
  final String number;
  final String reason;

  const OrderCancelled(this.number, this.reason);

  @override
  List<Object?> get props => [number, reason];
}

/// Real vaqt tinglash (ilova oldinda bo'lganda).
class OrdersWatchStarted extends OrdersEvent {
  const OrdersWatchStarted();
}

/// Ilova fonga o'tdi / chiqildi — tinglash to'xtaydi.
class OrdersWatchStopped extends OrdersEvent {
  const OrdersWatchStopped();
}

/// Buyurtma hodisasi keldi yoki qayta ulandi (ichki).
class _OrdersLiveChanged extends OrdersEvent {
  const _OrdersLiveChanged();
}
