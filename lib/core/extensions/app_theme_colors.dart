import '../../src.dart';

/// Yorug' va tungi rejimga mos ranglar (ThemeExtension).
///
/// Widgetlarda faqat shu orqali: `context.color.primary`, `context.color.surface`.
/// Qiymatlar [AppColors] palitrasidan olinadi.
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  /// Brend rangi.
  final Color primary;
  /// Brendning to'q varianti (gradient oxiri).
  final Color primaryDark;
  /// Brend rangining och foni (chip, ikonka foni).
  final Color primaryLight;
  /// Brend rangi ustidagi matn/ikonka.
  final Color onPrimary;
  /// Scaffold foni.
  final Color background;
  /// AppBar foni (fondan biroz to'qroq — ajralib turishi uchun).
  final Color appBar;
  /// Card, AppBar, BottomSheet foni.
  final Color surface;
  /// Ikkinchi darajali yuza (input, skeleton).
  final Color surfaceSecondary;
  /// Chegara va divider.
  final Color border;
  /// Asosiy matn.
  final Color textPrimary;
  /// Ikkinchi darajali matn.
  final Color textSecondary;
  /// Hint, o'chiq (disabled) ikonka.
  final Color hint;
  /// Standart ikonka rangi.
  final Color icon;
  /// Muvaffaqiyat.
  final Color success;
  /// Xatolik.
  final Color danger;
  /// Ogohlantirish.
  final Color warning;
  /// Ma'lumot.
  final Color info;
  /// Sevimlilar (yurak).
  final Color favorite;
  /// Brend gradienti boshi (banner, AI tugma).
  final Color gradientStart;
  /// Brend gradienti oxiri.
  final Color gradientEnd;
  /// Logo gradienti boshi.
  final Color logoGradientStart;
  /// Rasm ustidagi qoplama (matn o'qilishi uchun).
  final Color imageOverlay;
  /// Soya.
  final Color shadow;

  /// Kartalar soyasi (dizayn: yorug'da 1F3B8A 6%, tungida qora 26%).
  final Color cardShadow;

  const AppThemeColors({
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.onPrimary,
    required this.background,
    required this.appBar,
    required this.surface,
    required this.surfaceSecondary,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.hint,
    required this.icon,
    required this.success,
    required this.danger,
    required this.warning,
    required this.info,
    required this.favorite,
    required this.gradientStart,
    required this.gradientEnd,
    required this.logoGradientStart,
    required this.imageOverlay,
    required this.shadow,
    required this.cardShadow,
  });

  factory AppThemeColors.light() => const AppThemeColors(
        primary: AppColors.c2563EB,
        primaryDark: AppColors.c1D4ED8,
        primaryLight: AppColors.cE8EFFE,
        onPrimary: AppColors.cFFFFFF,
        background: AppColors.cFFFFFF,
        appBar: AppColors.cF1F5F9,
        surface: AppColors.cFFFFFF,
        surfaceSecondary: AppColors.cF3F4F6,
        border: AppColors.cE5E7EB,
        textPrimary: AppColors.c111827,
        textSecondary: AppColors.c6B7280,
        hint: AppColors.c9CA3AF,
        icon: AppColors.c111827,
        success: AppColors.c16A34A,
        danger: AppColors.cDC2626,
        warning: AppColors.cF59E0B,
        info: AppColors.c2563EB,
        favorite: AppColors.cEF4444,
        gradientStart: AppColors.c60A5FA,
        gradientEnd: AppColors.c2563EB,
        logoGradientStart: AppColors.c38BDF8,
        imageOverlay: AppColors.cCC0B1F4D,
        shadow: AppColors.c000000,
        cardShadow: Color(0x0F1F3B8A),
      );

  factory AppThemeColors.dark() => const AppThemeColors(
        primary: AppColors.c3B82F6,
        primaryDark: AppColors.c2563EB,
        primaryLight: AppColors.c1E3563,
        onPrimary: AppColors.cFFFFFF,
        background: AppColors.c0A0F1C,
        appBar: AppColors.c121A2B,
        surface: AppColors.c1A2436,
        surfaceSecondary: AppColors.c253149,
        border: AppColors.c334360,
        textPrimary: AppColors.cF1F5F9,
        textSecondary: AppColors.c94A3B8,
        hint: AppColors.c64748B,
        icon: AppColors.cF1F5F9,
        success: AppColors.c22C55E,
        danger: AppColors.cF87171,
        warning: AppColors.cFBBF24,
        info: AppColors.c60A5FA,
        favorite: AppColors.cF87171,
        gradientStart: AppColors.c3B82F6,
        gradientEnd: AppColors.c1D4ED8,
        logoGradientStart: AppColors.c38BDF8,
        imageOverlay: AppColors.cCC0B1F4D,
        shadow: AppColors.c000000,
        cardShadow: Color(0x42000000),
      );

  @override
  AppThemeColors copyWith({
    Color? primary,
    Color? primaryDark,
    Color? primaryLight,
    Color? onPrimary,
    Color? background,
    Color? appBar,
    Color? surface,
    Color? surfaceSecondary,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? hint,
    Color? icon,
    Color? success,
    Color? danger,
    Color? warning,
    Color? info,
    Color? favorite,
    Color? gradientStart,
    Color? gradientEnd,
    Color? logoGradientStart,
    Color? imageOverlay,
    Color? shadow,
    Color? cardShadow,
  }) {
    return AppThemeColors(
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      primaryLight: primaryLight ?? this.primaryLight,
      onPrimary: onPrimary ?? this.onPrimary,
      background: background ?? this.background,
      appBar: appBar ?? this.appBar,
      surface: surface ?? this.surface,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      hint: hint ?? this.hint,
      icon: icon ?? this.icon,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      favorite: favorite ?? this.favorite,
      gradientStart: gradientStart ?? this.gradientStart,
      gradientEnd: gradientEnd ?? this.gradientEnd,
      logoGradientStart: logoGradientStart ?? this.logoGradientStart,
      imageOverlay: imageOverlay ?? this.imageOverlay,
      shadow: shadow ?? this.shadow,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  AppThemeColors lerp(covariant ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      background: Color.lerp(background, other.background, t)!,
      appBar: Color.lerp(appBar, other.appBar, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSecondary: Color.lerp(surfaceSecondary, other.surfaceSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      hint: Color.lerp(hint, other.hint, t)!,
      icon: Color.lerp(icon, other.icon, t)!,
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      favorite: Color.lerp(favorite, other.favorite, t)!,
      gradientStart: Color.lerp(gradientStart, other.gradientStart, t)!,
      gradientEnd: Color.lerp(gradientEnd, other.gradientEnd, t)!,
      logoGradientStart: Color.lerp(logoGradientStart, other.logoGradientStart, t)!,
      imageOverlay: Color.lerp(imageOverlay, other.imageOverlay, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
    );
  }
}
