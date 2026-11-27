part of 'my_services_bloc.dart';

class MyServicesState extends Equatable {
  final RequestStatus status;
  final RequestStatus saveStatus;
  final List<MasterServiceEntity> services;
  final String? error;

  const MyServicesState({
    this.status = RequestStatus.initial,
    this.saveStatus = RequestStatus.initial,
    this.services = const [],
    this.error,
  });

  int get activeCount => services.where((s) => s.active).length;

  MyServicesState copyWith({
    RequestStatus? status,
    RequestStatus? saveStatus,
    List<MasterServiceEntity>? services,
    String? error,
  }) {
    return MyServicesState(
      status: status ?? this.status,
      saveStatus: saveStatus ?? this.saveStatus,
      services: services ?? this.services,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, saveStatus, services, error];
}
