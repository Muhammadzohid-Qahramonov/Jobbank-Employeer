import '../../../../../src.dart';

part 'earnings_event.dart';
part 'earnings_state.dart';

/// Daromad hisoboti (har bir sahifa uchun alohida: E6.1 — hafta, E6.2 — oy).
@injectable
class EarningsBloc extends Bloc<EarningsEvent, EarningsState> {
  final GetEarningsUseCase _getEarnings;

  EarningsBloc(this._getEarnings) : super(const EarningsState()) {
    on<EarningsPeriodChanged>(_onPeriodChanged);
    on<EarningsRangeSelected>(_onRangeSelected);
    on<EarningsRefreshed>(_onRefreshed);
  }

  Future<void> _onRangeSelected(EarningsRangeSelected event, Emitter<EarningsState> emit) async {
    final days = event.to.difference(event.from).inDays + 1;
    final period = days <= 7
        ? EarningsPeriod.week
        : (days <= 31 ? EarningsPeriod.month : EarningsPeriod.year);
    emit(state.copyWith(period: period, status: RequestStatus.loading, rangeFrom: event.from, rangeTo: event.to));
    // `GET /provider/earnings?period=custom&from=&to=` (statik rejimda — davr
    // namunasi tanlangan sanalar bilan).
    final result = await _getEarnings(EarningsQuery(period, from: event.from, to: event.to));
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (earnings) => emit(state.copyWith(
        status: RequestStatus.success,
        earnings: earnings.withRange(event.from, event.to),
      )),
    );
  }

  Future<void> _onPeriodChanged(EarningsPeriodChanged event, Emitter<EarningsState> emit) async {
    emit(state.copyWith(period: event.period, status: RequestStatus.loading, clearRange: true));
    final result = await _getEarnings(EarningsQuery(event.period));
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (earnings) => emit(state.copyWith(status: RequestStatus.success, earnings: earnings)),
    );
  }

  Future<void> _onRefreshed(EarningsRefreshed event, Emitter<EarningsState> emit) async {
    final from = state.rangeFrom;
    final to = state.rangeTo;
    final result = await _getEarnings(EarningsQuery(state.period, from: from, to: to));
    result.fold(
      (_) {},
      (earnings) => emit(state.copyWith(
        status: RequestStatus.success,
        earnings: from != null && to != null ? earnings.withRange(from, to) : earnings,
      )),
    );
    event.done?.complete();
  }
}
