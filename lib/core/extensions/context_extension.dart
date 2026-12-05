import '../../src.dart';

extension ContextExtension on BuildContext {
  MediaQueryData get mq => MediaQuery.of(this);

  /// Faqat ekran o'lchamiga bog'lanadi (`MediaQuery.sizeOf`): klaviatura
  /// ochilayotganda (har kadrda `viewInsets` o'zgaradi) vidjet qayta qurilmaydi.
  double get w => MediaQuery.sizeOf(this).width;

  double get h => MediaQuery.sizeOf(this).height;

  ThemeData get theme => Theme.of(this);

  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Yorug'/tungi rejimga mos ranglar.
  AppThemeColors get color => Theme.of(this).extension<AppThemeColors>()!;

  /// Matn uslublari (`context.appTextTheme.price`).
  AppTextTheme get appTextTheme => Theme.of(this).extension<AppTextTheme>()!;

  /// Burchak radiuslari (`context.radius.card`).
  AppThemeRadius get radius => Theme.of(this).extension<AppThemeRadius>()!;

  /// SVG ikonkalar (`AppSvgIcon(context.appSvgs.home)`).
  AppThemeSvgs get appSvgs => Theme.of(this).extension<AppThemeSvgs>()!;

  /// PNG rasmlar (`Image.asset(context.appPngs.plumbing)`).
  AppThemePngs get appPngs => Theme.of(this).extension<AppThemePngs>()!;

  /// Joriy til kodi: 'uz' | 'ru' | 'en'.
  String get lang => AppLocaleScope.of(this);

  /// Ilova matnlari joriy tilda.
  AppStrings get s => AppStrings(lang);
}
