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
  }

  Future<void> _onRangeSelected(EarningsRangeSelected event, Emitter<EarningsState> emit) async {
    final days = event.to.difference(event.from).inDays + 1;
    final period = days <= 7
        ? EarningsPeriod.week
        : (days <= 31 ? EarningsPeriod.month : EarningsPeriod.year);
    emit(state.copyWith(period: period, status: RequestStatus.loading));
    // API: oraliq bilan so'rov — _getEarnings(EarningsParams(from: event.from, to: event.to)).
    // STATIK: davr bo'yicha namuna ma'lumot, sanalar tanlangan oraliqqa almashtiriladi.
    final result = await _getEarnings(period);
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (earnings) => emit(state.copyWith(
        status: RequestStatus.success,
        earnings: earnings.withRange(event.from, event.to),
      )),
    );
  }

  Future<void> _onPeriodChanged(EarningsPeriodChanged event, Emitter<EarningsState> emit) async {
    emit(state.copyWith(period: event.period, status: RequestStatus.loading));
    final result = await _getEarnings(event.period);
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (earnings) => emit(state.copyWith(status: RequestStatus.success, earnings: earnings)),
    );
  }
}
