import '../../../../../src.dart';

part 'my_services_event.dart';
part 'my_services_state.dart';

/// "Mening xizmatlarim" — ilova darajasida (profil menyusidagi soni uchun ham).
@injectable
class MyServicesBloc extends Bloc<MyServicesEvent, MyServicesState> {
  final GetMyServicesUseCase _get;
  final SaveMyServiceUseCase _save;
  final SetServiceActiveUseCase _setActive;
  final DeleteMyServiceUseCase _delete;

  MyServicesBloc(this._get, this._save, this._setActive, this._delete)
      : super(const MyServicesState()) {
    on<MyServicesStarted>(_onStarted);
    on<MyServiceSaved>(_onSaved);
    on<MyServiceToggled>(_onToggled);
    on<MyServiceDeleted>(_onDeleted);
  }

  Future<void> _onStarted(MyServicesStarted event, Emitter<MyServicesState> emit) async {
    if (!event.silent) emit(state.copyWith(status: RequestStatus.loading));
    final result = await _get(const NoParams());
    result.fold(
      (failure) {
        // Fon yangilanishida xato bo'lsa — eski ma'lumot ko'rinib turadi.
        if (event.silent && state.status == RequestStatus.success) return;
        emit(state.copyWith(status: RequestStatus.failure, error: failure.message));
      },
      (services) => emit(state.copyWith(status: RequestStatus.success, services: services)),
    );
    event.done?.complete();
  }


  Future<void> _onSaved(MyServiceSaved event, Emitter<MyServicesState> emit) async {
    emit(state.copyWith(saveStatus: RequestStatus.loading));
    final result = await _save(event.service);
    result.fold(
      (failure) => emit(state.copyWith(saveStatus: RequestStatus.failure, error: failure.message)),
      (service) {
        final exists = state.services.any((s) => s.id == service.id);
        emit(state.copyWith(
          saveStatus: RequestStatus.success,
          services: exists
              ? [for (final s in state.services) s.id == service.id ? service : s]
              : [service, ...state.services],
        ));
      },
    );
  }

  Future<void> _onToggled(MyServiceToggled event, Emitter<MyServicesState> emit) async {
    // Darhol ko'rsatamiz.
    final previous = state.services;
    emit(state.copyWith(services: [
      for (final s in previous) s.id == event.id ? s.copyWith(active: event.active) : s,
    ]));
    final result = await _setActive(SetServiceActiveParams(id: event.id, active: event.active));
    result.fold(
      (failure) => emit(state.copyWith(services: previous, error: failure.message)),
      (_) {},
    );
  }

  Future<void> _onDeleted(MyServiceDeleted event, Emitter<MyServicesState> emit) async {
    // Darhol olib tashlaymiz, xato bo'lsa qaytaramiz.
    final previous = state.services;
    emit(state.copyWith(services: [for (final s in previous) if (s.id != event.id) s]));
    final result = await _delete(event.id);
    result.fold(
      (failure) => emit(state.copyWith(services: previous, error: failure.message)),
      (_) {},
    );
  }
}
