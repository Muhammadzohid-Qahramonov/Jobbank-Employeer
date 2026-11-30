import '../../../../../src.dart';

part 'home_event.dart';
part 'home_state.dart';

/// Bosh sahifa: onlayn holat va bugungi ko'rsatkichlar.
@injectable
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetDashboardUseCase _getDashboard;
  final SetOnlineUseCase _setOnline;

  HomeBloc(this._getDashboard, this._setOnline) : super(const HomeState()) {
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
}
