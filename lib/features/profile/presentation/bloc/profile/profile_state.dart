part of 'profile_bloc.dart';

class ProfileState extends Equatable {
  final RequestStatus status;

  /// Profilni saqlash holati (tahrirlash sahifasi uchun).
  final RequestStatus saveStatus;
  final MasterProfileEntity profile;
  final String? error;

  const ProfileState({
    this.status = RequestStatus.initial,
    this.saveStatus = RequestStatus.initial,
    this.profile = MasterProfileEntity.empty,
    this.error,
  });

  ProfileState copyWith({
    RequestStatus? status,
    RequestStatus? saveStatus,
    MasterProfileEntity? profile,
    String? error,
  }) {
    return ProfileState(
      status: status ?? this.status,
      saveStatus: saveStatus ?? this.saveStatus,
      profile: profile ?? this.profile,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, saveStatus, profile, error];
}
