part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileStarted extends ProfileEvent {
  /// `true` — fon yangilanishi: skelet/xato ko'rsatilmaydi, eski ma'lumot qoladi.
  final bool silent;

  /// Pull-to-refresh tugaganini bildiradi.
  final RefreshSignal? done;

  const ProfileStarted({this.silent = false, this.done});
}

class ProfileUpdated extends ProfileEvent {
  final MasterProfileEntity profile;

  const ProfileUpdated(this.profile);

  @override
  List<Object?> get props => [profile];
}

/// Profil tashqarida o'zgardi (masalan, avatar yuklandi) — holatni yangilash.
class ProfileChanged extends ProfileEvent {
  final MasterProfileEntity profile;

  const ProfileChanged(this.profile);

  @override
  List<Object?> get props => [profile];
}
