part of 'orders_bloc.dart';

class OrdersState extends Equatable {
  final RequestStatus status;
  final List<OrderEntity> orders;

  /// Hozir amal bajarilayotgan buyurtma (tugmada yuklanish ko'rsatish uchun).
  final String? busyNumber;
  final String? error;

  const OrdersState({
    this.status = RequestStatus.initial,
    this.orders = const [],
    this.busyNumber,
    this.error,
  });

  /// Yangi so'rovlar (tezkorlari birinchi).
  List<OrderEntity> get newRequests {
    final list = orders.where((o) => o.status == OrderStatus.newRequest).toList();
    list.sort((a, b) => (b.isQuick ? 1 : 0) - (a.isQuick ? 1 : 0));
    return list;
  }

  /// Faol buyurtmalar (biriktirilgan va boshlangan), yangilari yuqorida.
  List<OrderEntity> get active =>
      orders.where((o) => o.status.isActive).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Bajarilganlar (oxirgisi yuqorida).
  List<OrderEntity> get completed =>
      orders.where((o) => o.status == OrderStatus.completed).toList()
        ..sort((a, b) => (b.finishedAt ?? b.createdAt).compareTo(a.finishedAt ?? a.createdAt));

  OrderEntity? byNumber(String number) {
    for (final o in orders) {
      if (o.number == number) return o;
    }
    return null;
  }

  bool isBusy(String number) => busyNumber == number;

  OrdersState copyWith({
    RequestStatus? status,
    List<OrderEntity>? orders,
    String? busyNumber,
    String? error,
  }) {
    return OrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      // Har bir yangi holatda amal tugagan hisoblanadi.
      busyNumber: busyNumber,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, orders, busyNumber, error];
}
