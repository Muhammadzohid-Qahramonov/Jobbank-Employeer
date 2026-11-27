import '../../src.dart';

/// Matn uslublari (ThemeExtension). Widgetlarda: `context.appTextTheme.price`.
/// Rangi joriy rejimdagi [AppThemeColors] dan olinadi.
class AppTextTheme extends ThemeExtension<AppTextTheme> {
  /// Eng katta sarlavha.
  final TextStyle displayLarge;
  final TextStyle displayMedium;
  final TextStyle displaySmall;
  final TextStyle headlineLarge;
  final TextStyle headlineMedium;
  final TextStyle headlineSmall;
  /// Sahifa sarlavhasi.
  final TextStyle titleLarge;
  final TextStyle titleMedium;
  final TextStyle titleSmall;
  /// Asosiy matn.
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;
  final TextStyle labelLarge;
  final TextStyle labelMedium;
  final TextStyle labelSmall;
  /// AppBar sarlavhasi.
  final TextStyle appBarTitle;
  /// Bo'lim sarlavhasi ("Ommabop xizmatlar").
  final TextStyle sectionTitle;
  /// Tugma matni.
  final TextStyle button;
  /// Havola / "Barchasi" kabi matn tugmalar.
  final TextStyle textNavigation;
  /// Izoh matni.
  final TextStyle caption;
  /// TextField hint.
  final TextStyle mediumCaption;
  /// Narx.
  final TextStyle price;
  /// Pastki menyu yozuvi.
  final TextStyle navLabel;
  /// Chip matni.
  final TextStyle chip;

  const AppTextTheme({
    required this.displayLarge,
    required this.displayMedium,
    required this.displaySmall,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.titleLarge,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
    required this.appBarTitle,
    required this.sectionTitle,
    required this.button,
    required this.textNavigation,
    required this.caption,
    required this.mediumCaption,
    required this.price,
    required this.navLabel,
    required this.chip,
  });

  factory AppTextTheme.light() => AppTextTheme._from(AppThemeColors.light());

  factory AppTextTheme.dark() => AppTextTheme._from(AppThemeColors.dark());

  factory AppTextTheme._from(AppThemeColors c) {
    TextStyle style(double size, FontWeight weight, Color color, {double? height}) =>
        TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontFamilyFallback: AppTextStyles.fontFamilyFallback,
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: height,
        );

    return AppTextTheme(
      displayLarge: style(32, FontWeight.w700, c.textPrimary, height: 1.2),
      displayMedium: style(28, FontWeight.w700, c.textPrimary, height: 1.2),
      displaySmall: style(24, FontWeight.w700, c.textPrimary, height: 1.25),
      headlineLarge: style(22, FontWeight.w700, c.textPrimary),
      headlineMedium: style(20, FontWeight.w700, c.textPrimary),
      headlineSmall: style(18, FontWeight.w700, c.textPrimary),
      titleLarge: style(22, FontWeight.w700, c.textPrimary),
      titleMedium: style(16, FontWeight.w600, c.textPrimary),
      titleSmall: style(14, FontWeight.w600, c.textPrimary),
      bodyLarge: style(16, FontWeight.w400, c.textPrimary, height: 1.4),
      bodyMedium: style(14, FontWeight.w400, c.textPrimary, height: 1.4),
      bodySmall: style(12, FontWeight.w400, c.textSecondary, height: 1.35),
      labelLarge: style(14, FontWeight.w600, c.textPrimary),
      labelMedium: style(12, FontWeight.w600, c.textPrimary),
      labelSmall: style(11, FontWeight.w500, c.textSecondary),
      appBarTitle: style(18, FontWeight.w700, c.textPrimary),
      sectionTitle: style(18, FontWeight.w700, c.textPrimary),
      button: style(15, FontWeight.w600, c.onPrimary),
      textNavigation: style(14, FontWeight.w600, c.primary),
      caption: style(12, FontWeight.w400, c.textSecondary),
      mediumCaption: style(13, FontWeight.w500, c.hint),
      price: style(16, FontWeight.w700, c.primary),
      navLabel: style(11, FontWeight.w500, c.textSecondary),
      chip: style(13, FontWeight.w500, c.textPrimary),
    );
  }

  /// Material [TextTheme] — ThemeData.textTheme uchun.
  TextTheme get material => TextTheme(
        displayLarge: displayLarge,
        displayMedium: displayMedium,
        displaySmall: displaySmall,
        headlineLarge: headlineLarge,
        headlineMedium: headlineMedium,
        headlineSmall: headlineSmall,
        titleLarge: titleLarge,
        titleMedium: titleMedium,
        titleSmall: titleSmall,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelLarge: labelLarge,
        labelMedium: labelMedium,
        labelSmall: labelSmall,
      );

  @override
  AppTextTheme copyWith({
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? displaySmall,
    TextStyle? headlineLarge,
    TextStyle? headlineMedium,
    TextStyle? headlineSmall,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? titleSmall,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
    TextStyle? appBarTitle,
    TextStyle? sectionTitle,
    TextStyle? button,
    TextStyle? textNavigation,
    TextStyle? caption,
    TextStyle? mediumCaption,
    TextStyle? price,
    TextStyle? navLabel,
    TextStyle? chip,
  }) {
    return AppTextTheme(
      displayLarge: displayLarge ?? this.displayLarge,
      displayMedium: displayMedium ?? this.displayMedium,
      displaySmall: displaySmall ?? this.displaySmall,
      headlineLarge: headlineLarge ?? this.headlineLarge,
      headlineMedium: headlineMedium ?? this.headlineMedium,
      headlineSmall: headlineSmall ?? this.headlineSmall,
      titleLarge: titleLarge ?? this.titleLarge,
      titleMedium: titleMedium ?? this.titleMedium,
      titleSmall: titleSmall ?? this.titleSmall,
      bodyLarge: bodyLarge ?? this.bodyLarge,
      bodyMedium: bodyMedium ?? this.bodyMedium,
      bodySmall: bodySmall ?? this.bodySmall,
      labelLarge: labelLarge ?? this.labelLarge,
      labelMedium: labelMedium ?? this.labelMedium,
      labelSmall: labelSmall ?? this.labelSmall,
      appBarTitle: appBarTitle ?? this.appBarTitle,
      sectionTitle: sectionTitle ?? this.sectionTitle,
      button: button ?? this.button,
      textNavigation: textNavigation ?? this.textNavigation,
      caption: caption ?? this.caption,
      mediumCaption: mediumCaption ?? this.mediumCaption,
      price: price ?? this.price,
      navLabel: navLabel ?? this.navLabel,
      chip: chip ?? this.chip,
    );
  }

  @override
  AppTextTheme lerp(covariant ThemeExtension<AppTextTheme>? other, double t) {
    if (other is! AppTextTheme) return this;
    return AppTextTheme(
      displayLarge: TextStyle.lerp(displayLarge, other.displayLarge, t)!,
      displayMedium: TextStyle.lerp(displayMedium, other.displayMedium, t)!,
      displaySmall: TextStyle.lerp(displaySmall, other.displaySmall, t)!,
      headlineLarge: TextStyle.lerp(headlineLarge, other.headlineLarge, t)!,
      headlineMedium: TextStyle.lerp(headlineMedium, other.headlineMedium, t)!,
      headlineSmall: TextStyle.lerp(headlineSmall, other.headlineSmall, t)!,
      titleLarge: TextStyle.lerp(titleLarge, other.titleLarge, t)!,
      titleMedium: TextStyle.lerp(titleMedium, other.titleMedium, t)!,
      titleSmall: TextStyle.lerp(titleSmall, other.titleSmall, t)!,
      bodyLarge: TextStyle.lerp(bodyLarge, other.bodyLarge, t)!,
      bodyMedium: TextStyle.lerp(bodyMedium, other.bodyMedium, t)!,
      bodySmall: TextStyle.lerp(bodySmall, other.bodySmall, t)!,
      labelLarge: TextStyle.lerp(labelLarge, other.labelLarge, t)!,
      labelMedium: TextStyle.lerp(labelMedium, other.labelMedium, t)!,
      labelSmall: TextStyle.lerp(labelSmall, other.labelSmall, t)!,
      appBarTitle: TextStyle.lerp(appBarTitle, other.appBarTitle, t)!,
      sectionTitle: TextStyle.lerp(sectionTitle, other.sectionTitle, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
      textNavigation: TextStyle.lerp(textNavigation, other.textNavigation, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      mediumCaption: TextStyle.lerp(mediumCaption, other.mediumCaption, t)!,
      price: TextStyle.lerp(price, other.price, t)!,
      navLabel: TextStyle.lerp(navLabel, other.navLabel, t)!,
      chip: TextStyle.lerp(chip, other.chip, t)!,
    );
  }
}
