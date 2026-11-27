part of 'theme_bloc.dart';

class ThemeState extends Equatable {
  final AppThemeMode mode;

  const ThemeState({this.mode = AppThemeMode.system});

  ThemeMode get themeMode => mode.themeMode;

  @override
  List<Object?> get props => [mode];
}
