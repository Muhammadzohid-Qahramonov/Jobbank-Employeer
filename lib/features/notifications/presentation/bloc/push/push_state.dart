part of 'push_bloc.dart';

/// Bir martalik natija — [PushListener] bajaradi (har safar yangi obyekt).
sealed class PushEffect {
  const PushEffect();
}

/// Ilova ochiq paytda kelgan push.
class PushArrived extends PushEffect {
  /// Ro'yxatga qo'shiladigan bildirishnoma (`notification_id` bo'lsa).
  final NotificationEntity? notification;

  /// Server `type` (`new_order`, `chat_message`, ...).
  final String type;

  /// Push'ning `data` qismi — banner bosilganda [PushTapped] ga beriladi.
  final Map<String, dynamic> data;
  final String title;
  final String body;

  /// Yuboruvchi / mijoz rasmi (to'liq URL), bo'lsa.
  final String? imageUrl;

  /// Chat xabari bo'lsa — buyurtma raqami (shu chat ochiq bo'lsa xabar
  /// ko'rsatilmaydi).
  final String? chatNumber;
  final bool refreshOrders;
  final bool refreshChats;

  PushArrived({
    required this.notification,
    required this.type,
    required this.data,
    required this.title,
    required this.body,
    required this.imageUrl,
    required this.chatNumber,
    required this.refreshOrders,
    required this.refreshChats,
  });

  bool get isChat => type == 'chat_message';
}

/// Push bosildi — bildirishnoma o'qilgan bo'ladi va sahifa ochiladi.
class PushOpened extends PushEffect {
  final String location;

  /// `true` — tab (go), `false` — ustiga ochiladi (push).
  final bool replace;

  /// O'qilgan qilinadigan bildirishnoma (`notification_id`).
  final String? notificationId;
  final bool refreshOrders;
  final bool refreshChats;

  PushOpened({
    required this.location,
    required this.replace,
    required this.notificationId,
    required this.refreshOrders,
    required this.refreshChats,
  });
}

class PushState extends Equatable {
  final PushEffect? effect;

  const PushState({this.effect});

  @override
  List<Object?> get props => [effect];
}
