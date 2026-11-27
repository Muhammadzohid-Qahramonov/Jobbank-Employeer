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

  const DashboardEntity({
    this.online = false,
    this.todayEarnings = 0,
    this.todayJobs = 0,
    this.rating = 0,
  });

  DashboardEntity copyWith({bool? online}) => DashboardEntity(
        online: online ?? this.online,
        todayEarnings: todayEarnings,
        todayJobs: todayJobs,
        rating: rating,
      );

  @override
  List<Object?> get props => [online, todayEarnings, todayJobs, rating];
}
