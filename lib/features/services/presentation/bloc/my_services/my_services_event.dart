part of 'my_services_bloc.dart';

sealed class MyServicesEvent extends Equatable {
  const MyServicesEvent();

  @override
  List<Object?> get props => [];
}

class MyServicesStarted extends MyServicesEvent {
  const MyServicesStarted();
}

class MyServiceSaved extends MyServicesEvent {
  final MasterServiceEntity service;

  const MyServiceSaved(this.service);

  @override
  List<Object?> get props => [service];
}

class MyServiceToggled extends MyServicesEvent {
  final String id;
  final bool active;

  const MyServiceToggled(this.id, this.active);

  @override
  List<Object?> get props => [id, active];
}

class MyServiceDeleted extends MyServicesEvent {
  final String id;

  const MyServiceDeleted(this.id);

  @override
  List<Object?> get props => [id];
}
