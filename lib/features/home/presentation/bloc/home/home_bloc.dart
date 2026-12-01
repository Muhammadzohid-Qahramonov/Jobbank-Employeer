import 'dart:async';

import '../../../../../src.dart';

part 'home_event.dart';
part 'home_state.dart';

/// Bosh sahifa: onlayn holat va bugungi ko'rsatkichlar.
@injectable
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetDashboardUseCase _getDashboard;
  final SetOnlineUseCase _setOnline;
  final ReportLocationUseCase _reportLocation;

  HomeBloc(this._getDashboard, this._setOnline, this._reportLocation) : super(const HomeState()) {
    on<HomeLocationTrackingStarted>(_onTrackingStarted);
    on<HomeLocationTrackingStopped>(_onTrackingStopped);
    on<_HomeLocationTick>(_onLocationTick);
    on<HomeStarted>(_onStarted);
    on<HomeOnlineToggled>(_onToggled);
  }

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    if (!event.silent) emit(state.copyWith(status: RequestStatus.loading));
    final result = await _getDashboard(const NoParams());
    result.fold(
      (failure) {
        // Fon yangilanishida xato bo'lsa — eski ma'lumot ko'rinib turadi.
        if (event.silent && state.status == RequestStatus.success) return;
        emit(state.copyWith(status: RequestStatus.failure, error: failure.message));
      },
      (dashboard) => emit(state.copyWith(status: RequestStatus.success, dashboard: dashboard)),
    );
    event.done?.complete();
  }


  Future<void> _onToggled(HomeOnlineToggled event, Emitter<HomeState> emit) async {
    // Darhol ko'rsatamiz, xato bo'lsa qaytaramiz.
    final previous = state.dashboard;
    emit(state.copyWith(dashboard: previous.copyWith(online: event.online)));
    final result = await _setOnline(event.online);
    result.fold(
      (failure) => emit(state.copyWith(dashboard: previous, error: failure.message)),
      (online) => emit(state.copyWith(dashboard: state.dashboard.copyWith(online: online))),
    );
  }

  /// Onlayn paytda joylashuv har 5 daqiqada yuboriladi (`POST /provider/location`).
  static const Duration _locationEvery = Duration(minutes: 5);

  Timer? _locationTimer;
  DateTime? _lastLocationAt;

  void _onTrackingStarted(HomeLocationTrackingStarted event, Emitter<HomeState> emit) {
    if (StaticMode.enabled) return;
    _locationTimer?.cancel();
    _locationTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!isClosed) add(const _HomeLocationTick());
    });
  }

  void _onTrackingStopped(HomeLocationTrackingStopped event, Emitter<HomeState> emit) {
    _locationTimer?.cancel();
    _locationTimer = null;
  }

  Future<void> _onLocationTick(_HomeLocationTick event, Emitter<HomeState> emit) async {
    final last = _lastLocationAt;
    if (!state.online || (last != null && DateTime.now().difference(last) < _locationEvery)) return;
    _lastLocationAt = DateTime.now();
    await _reportLocation(const NoParams());
  }

  @override
  Future<void> close() {
    _locationTimer?.cancel();
    return super.close();
  }
}
