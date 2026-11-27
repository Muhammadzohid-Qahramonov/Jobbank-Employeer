part of 'work_settings_bloc.dart';

sealed class WorkSettingsEvent extends Equatable {
  const WorkSettingsEvent();

  @override
  List<Object?> get props => [];
}

class WorkSettingsStarted extends WorkSettingsEvent {
  const WorkSettingsStarted();
}

/// Jadval yoki hudud sahifasida "Saqlash".
class WorkSettingsSaved extends WorkSettingsEvent {
  final WorkSettingsEntity settings;

  const WorkSettingsSaved(this.settings);

  @override
  List<Object?> get props => [settings];
}
