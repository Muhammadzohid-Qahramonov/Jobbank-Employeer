part of 'work_settings_bloc.dart';

class WorkSettingsState extends Equatable {
  final RequestStatus status;
  final RequestStatus saveStatus;
  final WorkSettingsEntity settings;
  final String? error;

  const WorkSettingsState({
    this.status = RequestStatus.initial,
    this.saveStatus = RequestStatus.initial,
    this.settings = const WorkSettingsEntity(),
    this.error,
  });

  WorkSettingsState copyWith({
    RequestStatus? status,
    RequestStatus? saveStatus,
    WorkSettingsEntity? settings,
    String? error,
  }) {
    return WorkSettingsState(
      status: status ?? this.status,
      saveStatus: saveStatus ?? this.saveStatus,
      settings: settings ?? this.settings,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, saveStatus, settings, error];
}
