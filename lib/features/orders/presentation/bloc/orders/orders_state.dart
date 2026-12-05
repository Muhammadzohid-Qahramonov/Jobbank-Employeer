part of 'orders_bloc.dart';

class OrdersState extends Equatable {
  final RequestStatus status;
  final List<OrderEntity> orders;

  /// Hozir amal bajarilayotgan buyurtma (tugmada yuklanish ko'rsatish uchun).
  final String? busyNumber;
  final String? error;

  /// Oxirgi amal xatosi (kod va `data` bilan, masalan `provider_busy`).
  final Failure? failure;

  /// Real vaqt hodisasi kelgan sari oshadi (bosh sahifa shunga qarab yangilanadi).
  final int liveVersion;

  /// Oxirgi yangilanishda paydo bo'lgan yangi tezkor takliflar (raqamlari) va
  /// hisoblagich — [PushListener] vibratsiya + ilova ichidagi xabar beradi
  /// (push kelmagan bo'lsa ham, masalan faqat Pusher `order.offered`).
  final List<String> offered;
  final int offeredSeq;

  const OrdersState({
    this.status = RequestStatus.initial,
    this.orders = const [],
    this.busyNumber,
    this.error,
    this.failure,
    this.liveVersion = 0,
    this.offered = const [],
    this.offeredSeq = 0,
  });

  /// Usta band: tugallanmagan buyurtmasi bor (`409 provider_busy`).
  String? get busyActiveOrder {
    final f = failure;
    if (f is! ServerFailure || f.code != 'provider_busy') return null;
    final active = jsonMap(f.data['active_order']);
    final id = jsonIntOrNull(active['id']);
    return jsonStringOrNull(active['number']) ?? (id == null ? null : 'JB-$id');
  }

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
    Failure? failure,
    List<String>? offered,
    int? offeredSeq,
  }) {
    return OrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      // Har bir yangi holatda amal tugagan hisoblanadi.
      busyNumber: busyNumber,
      error: error,
      failure: failure,
      liveVersion: liveVersion,
      offered: offered ?? this.offered,
      offeredSeq: offeredSeq ?? this.offeredSeq,
    );
  }

  @override
  List<Object?> get props => [status, orders, busyNumber, error, failure, liveVersion, offeredSeq];
}
