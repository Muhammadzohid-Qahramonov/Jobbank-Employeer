part of 'earnings_bloc.dart';

sealed class EarningsEvent extends Equatable {
  const EarningsEvent();

  @override
  List<Object?> get props => [];
}

/// Davr tanlandi (sahifa ochilganda ham shu yuboriladi).
class EarningsPeriodChanged extends EarningsEvent {
  final EarningsPeriod period;

  const EarningsPeriodChanged(this.period);

  @override
  List<Object?> get props => [period];
}

/// Kalendardan oraliq tanlandi (dizayn E10.7).
class EarningsRangeSelected extends EarningsEvent {
  final DateTime from;
  final DateTime to;

  const EarningsRangeSelected(this.from, this.to);

  @override
  List<Object?> get props => [from, to];
}

/// Pull-to-refresh: joriy davr (yoki tanlangan oraliq) qayta yuklanadi.
class EarningsRefreshed extends EarningsEvent {
  final RefreshSignal? done;

  const EarningsRefreshed({this.done});
}
