part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeStarted extends HomeEvent {
  const HomeStarted();
}

class HomeOnlineToggled extends HomeEvent {
  final bool online;

  const HomeOnlineToggled(this.online);

  @override
  List<Object?> get props => [online];
}
