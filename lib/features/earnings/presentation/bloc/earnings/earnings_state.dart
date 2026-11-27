part of 'earnings_bloc.dart';

class EarningsState extends Equatable {
  final EarningsPeriod period;
  final RequestStatus status;
  final EarningsEntity? earnings;
  final String? error;

  const EarningsState({
    this.period = EarningsPeriod.week,
    this.status = RequestStatus.initial,
    this.earnings,
    this.error,
  });

  EarningsState copyWith({
    EarningsPeriod? period,
    RequestStatus? status,
    EarningsEntity? earnings,
    String? error,
  }) {
    return EarningsState(
      period: period ?? this.period,
      status: status ?? this.status,
      earnings: earnings ?? this.earnings,
      error: error,
    );
  }

  @override
  List<Object?> get props => [period, status, earnings, error];
}
