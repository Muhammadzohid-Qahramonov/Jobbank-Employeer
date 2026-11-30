part of 'earnings_bloc.dart';

class EarningsState extends Equatable {
  final EarningsPeriod period;
  final RequestStatus status;
  final EarningsEntity? earnings;
  final String? error;

  /// Kalendardan tanlangan oraliq (davr chiplari tanlansa — `null`).
  final DateTime? rangeFrom;
  final DateTime? rangeTo;

  const EarningsState({
    this.period = EarningsPeriod.week,
    this.status = RequestStatus.initial,
    this.earnings,
    this.error,
    this.rangeFrom,
    this.rangeTo,
  });

  EarningsState copyWith({
    EarningsPeriod? period,
    RequestStatus? status,
    EarningsEntity? earnings,
    String? error,
    DateTime? rangeFrom,
    DateTime? rangeTo,
    bool clearRange = false,
  }) {
    return EarningsState(
      period: period ?? this.period,
      status: status ?? this.status,
      earnings: earnings ?? this.earnings,
      error: error,
      rangeFrom: clearRange ? null : (rangeFrom ?? this.rangeFrom),
      rangeTo: clearRange ? null : (rangeTo ?? this.rangeTo),
    );
  }

  @override
  List<Object?> get props => [period, status, earnings, error, rangeFrom, rangeTo];
}
