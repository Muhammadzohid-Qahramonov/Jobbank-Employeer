part of 'theme_bloc.dart';

sealed class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => [];
}

/// Ilova ishga tushganda saqlangan rejimni o'qish.
class ThemeStarted extends ThemeEvent {
  const ThemeStarted();
}

class ThemeModeChanged extends ThemeEvent {
  final AppThemeMode mode;

  const ThemeModeChanged(this.mode);

  @override
  List<Object?> get props => [mode];
}
