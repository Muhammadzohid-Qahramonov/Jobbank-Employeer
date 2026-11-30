part of 'work_settings_bloc.dart';

sealed class WorkSettingsEvent extends Equatable {
  const WorkSettingsEvent();

  @override
  List<Object?> get props => [];
}

class WorkSettingsStarted extends WorkSettingsEvent {
  /// `true` — fon yangilanishi: skelet/xato ko'rsatilmaydi, eski ma'lumot qoladi.
  final bool silent;

  /// Pull-to-refresh tugaganini bildiradi.
  final RefreshSignal? done;

  const WorkSettingsStarted({this.silent = false, this.done});
}

/// Jadval yoki hudud sahifasida "Saqlash".
class WorkSettingsSaved extends WorkSettingsEvent {
  final WorkSettingsEntity settings;

  const WorkSettingsSaved(this.settings);

  @override
  List<Object?> get props => [settings];
}
