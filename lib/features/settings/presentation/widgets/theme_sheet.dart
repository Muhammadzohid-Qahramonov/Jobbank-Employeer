import '../../../../src.dart';

/// Ko'rinish rejimini tanlash oynasi.
abstract class ThemeSheet {
  static String iconOf(BuildContext context, AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.system:
        return context.appSvgs.category;
      case AppThemeMode.light:
        return context.appSvgs.sun;
      case AppThemeMode.dark:
        return context.appSvgs.moon;
    }
  }

  static String labelOf(BuildContext context, AppThemeMode mode) {
    final s = context.s;
    switch (mode) {
      case AppThemeMode.system:
        return s.themeSystem;
      case AppThemeMode.light:
        return s.themeLight;
      case AppThemeMode.dark:
        return s.themeDark;
    }
  }

  static String subtitleOf(BuildContext context, AppThemeMode mode) {
    final s = context.s;
    switch (mode) {
      case AppThemeMode.system:
        return s.themeSystemHint;
      case AppThemeMode.light:
        return s.themeLightHint;
      case AppThemeMode.dark:
        return s.themeDarkHint;
    }
  }

  static Color colorOf(BuildContext context, AppThemeMode mode) =>
      mode == AppThemeMode.light ? context.color.warning : context.color.primary;

  /// "Ko'rinish" oynasi (dizayn E10.10).
  static Future<void> show(BuildContext context) {
    final bloc = context.read<ThemeBloc>();
    final current = bloc.state.mode;
    const order = [AppThemeMode.system, AppThemeMode.light, AppThemeMode.dark];
    return showAppSheet<void>(
      context,
      builder: (sheetContext) => AppSheetBody(
        title: sheetContext.s.appearance,
        children: [
          for (final mode in order)
            SheetActionTile(
              icon: iconOf(sheetContext, mode),
              color: colorOf(sheetContext, mode),
              title: labelOf(sheetContext, mode),
              subtitle: mode == AppThemeMode.system ? subtitleOf(sheetContext, mode) : null,
              trailing: SheetTileTrailing.radio,
              selected: mode == current,
              onTap: () {
                bloc.add(ThemeModeChanged(mode));
                Navigator.of(sheetContext).pop();
              },
            ),
        ],
      ),
    );
  }
}
