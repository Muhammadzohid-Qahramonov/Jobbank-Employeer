part of 'home_bloc.dart';

class HomeState extends Equatable {
  final RequestStatus status;
  final DashboardEntity dashboard;
  final String? error;

  const HomeState({
    this.status = RequestStatus.initial,
    this.dashboard = const DashboardEntity(),
    this.error,
  });

  bool get online => dashboard.online;

  HomeState copyWith({RequestStatus? status, DashboardEntity? dashboard, String? error}) {
    return HomeState(
      status: status ?? this.status,
      dashboard: dashboard ?? this.dashboard,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, dashboard, error];
}
