import '../../../../src.dart';

/// Bosh sahifa ko'rsatkichlari (dizayn E2.1 / E2.2).
class DashboardEntity extends Equatable {
  /// Usta hozir buyurtma qabul qilyaptimi.
  final bool online;

  /// Bugungi daromad, so'm.
  final int todayEarnings;

  /// Bugun bajarilgan ishlar soni.
  final int todayJobs;

  /// O'rtacha reyting.
  final double rating;

  /// Joriy obuna (`dashboard.subscription`); `null` — faol obuna yo'q.
  final SubscriptionInfo? subscription;

  /// Obuna ma'lumoti dashboard javobida bormi (statik rejim / eski server — yo'q).
  final bool subscriptionKnown;

  /// Chatdagi o'qilmagan xabarlar jami (`unread_messages`).
  final int unreadMessages;

  /// Tugallanmagan buyurtma raqami (`active_order.number`) — bo'lsa, usta
  /// yangi buyurtma ololmaydi.
  final String? activeOrderNumber;

  const DashboardEntity({
    this.online = false,
    this.todayEarnings = 0,
    this.todayJobs = 0,
    this.rating = 0,
    this.subscription,
    this.subscriptionKnown = false,
    this.unreadMessages = 0,
    this.activeOrderNumber,
  });

  DashboardEntity copyWith({bool? online}) => DashboardEntity(
        online: online ?? this.online,
        todayEarnings: todayEarnings,
        todayJobs: todayJobs,
        rating: rating,
        subscription: subscription,
        subscriptionKnown: subscriptionKnown,
        unreadMessages: unreadMessages,
        activeOrderNumber: activeOrderNumber,
      );

  @override
  List<Object?> get props =>
      [online, todayEarnings, todayJobs, rating, subscription, subscriptionKnown, unreadMessages, activeOrderNumber];
}

/// Ustaning faol obunasi.
class SubscriptionInfo extends Equatable {
  final String planTitle;
  final DateTime? expiresAt;
  final int daysLeft;

  const SubscriptionInfo({required this.planTitle, this.expiresAt, this.daysLeft = 0});

  @override
  List<Object?> get props => [planTitle, expiresAt, daysLeft];
}
