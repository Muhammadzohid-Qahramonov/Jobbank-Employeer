part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeStarted extends HomeEvent {
  /// `true` — fon yangilanishi: skelet/xato ko'rsatilmaydi, eski ma'lumot qoladi.
  final bool silent;

  /// Pull-to-refresh tugaganini bildiradi.
  final RefreshSignal? done;

  const HomeStarted({this.silent = false, this.done});
}

class HomeOnlineToggled extends HomeEvent {
  final bool online;

  const HomeOnlineToggled(this.online);

  @override
  List<Object?> get props => [online];
}

/// Onlayn ustaning joylashuvini yuborib turish (ilova oldinda bo'lganda).
class HomeLocationTrackingStarted extends HomeEvent {
  const HomeLocationTrackingStarted();
}

/// Ilova fonga o'tdi / chiqildi.
class HomeLocationTrackingStopped extends HomeEvent {
  const HomeLocationTrackingStopped();
}

class _HomeLocationTick extends HomeEvent {
  const _HomeLocationTick();
}
