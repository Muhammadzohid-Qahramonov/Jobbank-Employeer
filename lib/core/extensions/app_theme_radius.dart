import '../../src.dart';

/// Burchak radiuslari (ThemeExtension). Widgetlarda: `context.radius.card`.
class AppThemeRadius extends ThemeExtension<AppThemeRadius> {
  /// TextField / qidiruv maydoni.
  final BorderRadius textField;

  /// Tugmalar.
  final BorderRadius button;

  /// Kartalar (xizmat, kategoriya).
  final BorderRadius card;

  /// Kichik elementlar (badge, teg).
  final BorderRadius small;

  /// Chip va "pill" shakllar.
  final BorderRadius chip;

  /// Dialog oynalar.
  final BorderRadius dialog;

  /// Bottom sheet (faqat yuqori burchaklar).
  final BorderRadius sheet;

  /// Kvadrat ikonka tugmalari va ikonka fonlari.
  final BorderRadius iconButton;

  const AppThemeRadius({
    required this.textField,
    required this.button,
    required this.card,
    required this.small,
    required this.chip,
    required this.dialog,
    required this.sheet,
    required this.iconButton,
  });

  factory AppThemeRadius.value() => const AppThemeRadius(
        textField: BorderRadius.all(Radius.circular(12)),
        button: BorderRadius.all(Radius.circular(12)),
        card: BorderRadius.all(Radius.circular(16)),
        small: BorderRadius.all(Radius.circular(8)),
        chip: BorderRadius.all(Radius.circular(20)),
        dialog: BorderRadius.all(Radius.circular(16)),
        sheet: BorderRadius.vertical(top: Radius.circular(20)),
        iconButton: BorderRadius.all(Radius.circular(12)),
      );

  @override
  AppThemeRadius copyWith({
    BorderRadius? textField,
    BorderRadius? button,
    BorderRadius? card,
    BorderRadius? small,
    BorderRadius? chip,
    BorderRadius? dialog,
    BorderRadius? sheet,
    BorderRadius? iconButton,
  }) {
    return AppThemeRadius(
      textField: textField ?? this.textField,
      button: button ?? this.button,
      card: card ?? this.card,
      small: small ?? this.small,
      chip: chip ?? this.chip,
      dialog: dialog ?? this.dialog,
      sheet: sheet ?? this.sheet,
      iconButton: iconButton ?? this.iconButton,
    );
  }

  @override
  AppThemeRadius lerp(covariant ThemeExtension<AppThemeRadius>? other, double t) {
    if (other is! AppThemeRadius) return this;
    return AppThemeRadius(
      textField: BorderRadius.lerp(textField, other.textField, t)!,
      button: BorderRadius.lerp(button, other.button, t)!,
      card: BorderRadius.lerp(card, other.card, t)!,
      small: BorderRadius.lerp(small, other.small, t)!,
      chip: BorderRadius.lerp(chip, other.chip, t)!,
      dialog: BorderRadius.lerp(dialog, other.dialog, t)!,
      sheet: BorderRadius.lerp(sheet, other.sheet, t)!,
      iconButton: BorderRadius.lerp(iconButton, other.iconButton, t)!,
    );
  }
}
