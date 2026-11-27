import '../../../../../src.dart';

part 'profile_event.dart';
part 'profile_state.dart';

/// Usta profili — ilova darajasida (bosh sahifa sarlavhasi, profil sahifasi).
@injectable
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfileUseCase _getProfile;
  final UpdateProfileUseCase _updateProfile;

  ProfileBloc(this._getProfile, this._updateProfile) : super(const ProfileState()) {
    on<ProfileStarted>(_onStarted);
    on<ProfileUpdated>(_onUpdated);
  }

  Future<void> _onStarted(ProfileStarted event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await _getProfile(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (profile) => emit(state.copyWith(status: RequestStatus.success, profile: profile)),
    );
  }

  Future<void> _onUpdated(ProfileUpdated event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(saveStatus: RequestStatus.loading));
    final result = await _updateProfile(event.profile);
    result.fold(
      (failure) => emit(state.copyWith(saveStatus: RequestStatus.failure, error: failure.message)),
      (profile) => emit(state.copyWith(saveStatus: RequestStatus.success, profile: profile)),
    );
  }
}
