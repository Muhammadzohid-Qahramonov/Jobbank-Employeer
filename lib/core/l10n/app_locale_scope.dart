import '../../src.dart';

/// Joriy tilni widget daraxti bo'ylab tarqatadi. Til almashganda
/// `context.s` / `context.lang` ishlatgan barcha widgetlar qayta chiziladi.
class AppLocaleScope extends InheritedWidget {
  final String lang;

  const AppLocaleScope({super.key, required this.lang, required super.child});

  static String of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppLocaleScope>()?.lang ??
      AppLocale.current;

  @override
  bool updateShouldNotify(AppLocaleScope oldWidget) => oldWidget.lang != lang;
}
