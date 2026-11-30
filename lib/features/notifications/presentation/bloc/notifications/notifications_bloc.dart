import '../../../../../src.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// Bildirishnomalar — ilova darajasida (bosh sahifadagi qizil nuqta uchun).
@injectable
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final GetNotificationsUseCase _get;
  final MarkNotificationsReadUseCase _markRead;

  NotificationsBloc(this._get, this._markRead) : super(const NotificationsState()) {
    on<NotificationsStarted>(_onStarted);
    on<NotificationsMarkedRead>(_onMarkedRead);
  }

  Future<void> _onStarted(NotificationsStarted event, Emitter<NotificationsState> emit) async {
    if (!event.silent) emit(state.copyWith(status: RequestStatus.loading));
    final result = await _get(const NoParams());
    result.fold(
      (failure) {
        // Fon yangilanishida xato bo'lsa — eski ma'lumot ko'rinib turadi.
        if (event.silent && state.status == RequestStatus.success) return;
        emit(state.copyWith(status: RequestStatus.failure, error: failure.message));
      },
      (items) => emit(state.copyWith(status: RequestStatus.success, items: items)),
    );
    event.done?.complete();
  }


  Future<void> _onMarkedRead(NotificationsMarkedRead event, Emitter<NotificationsState> emit) async {
    emit(state.copyWith(items: [for (final n in state.items) n.markRead()]));
    await _markRead(const NoParams());
  }
}
