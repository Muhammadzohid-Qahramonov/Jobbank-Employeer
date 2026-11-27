import '../../../../src.dart';

/// Holat rangi va nomi.
extension OrderStatusView on OrderStatus {
  Color colorOf(BuildContext context) {
    final c = context.color;
    return switch (this) {
      OrderStatus.newRequest => c.primary,
      OrderStatus.assigned => c.primary,
      OrderStatus.started => c.warning,
      OrderStatus.completed => c.success,
      OrderStatus.cancelled => c.danger,
    };
  }

  String labelOf(AppStrings s) => switch (this) {
        OrderStatus.newRequest => s.statusNewRequest,
        OrderStatus.assigned => s.statusAssigned,
        OrderStatus.started => s.statusStarted,
        OrderStatus.completed => s.statusCompleted,
        OrderStatus.cancelled => s.statusCancelled,
      };
}

/// Buyurtma uchun tayyor matnlar.
extension OrderEntityView on OrderEntity {
  /// "Rozetka o'rnatish (3 ta)".
  String titleWithQuantity(AppStrings s) =>
      quantity > 1 ? '$serviceTitle (${s.pieces(quantity)})' : serviceTitle;

  /// "Elektrika · 3 ta".
  String categoryWithQuantity(BuildContext context) {
    final category = kind.categoryOf(context.lang);
    return quantity > 1 ? '$category · ${context.s.pieces(quantity)}' : category;
  }

  /// "Chilonzor 9-kv · 2.4 km" — manzilning birinchi qismi va masofa
  /// (dizayn E2.1 `MetaRow`).
  String areaWithDistance(AppStrings s) {
    final area = address.split(',').first.trim();
    return distanceKm == null ? area : '$area · ${s.km(distanceKm!)}';
  }

  /// "Chilonzor 9-kv, 12-uy · 2.4 km".
  String addressWithDistance(AppStrings s) =>
      distanceKm == null ? address : '$address · ${s.km(distanceKm!)}';
}

/// Holat yorlig'i ("● Qabul qilindi").
class OrderStatusPill extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return StatusPill(label: status.labelOf(context.s), color: status.colorOf(context));
  }
}
