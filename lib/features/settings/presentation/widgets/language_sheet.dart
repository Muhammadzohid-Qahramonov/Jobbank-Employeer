import '../../../../src.dart';

/// Til tanlash oynasi (pastdan ochiladi). Profil sahifasidan chaqiriladi.
abstract class LanguageSheet {
  static const Map<String, String> _labels = {
    AppLocale.uz: "O'zbekcha",
    AppLocale.uzCyrl: 'Ўзбекча',
    AppLocale.ru: 'Русский',
    AppLocale.en: 'English',
  };

  /// Oynadagi nomlar — yozuv turi bilan (dizayn E10.11).
  static const Map<String, String> _sheetLabels = {
    AppLocale.uz: "O'zbekcha (lotin)",
    AppLocale.uzCyrl: 'Ўзбекча (кирилл)',
  };

  static const Map<String, String> _flags = {
    AppLocale.uz: '🇺🇿',
    AppLocale.uzCyrl: '🇺🇿',
    AppLocale.ru: '🇷🇺',
    AppLocale.en: '🇬🇧',
  };

  static String labelOf(String code) => _labels[code] ?? code;

  /// Yozuv turi bilan to'liq nom — "O'zbekcha (lotin)" (dizayn E8.1, E10.11).
  static String fullLabelOf(String code) => _sheetLabels[code] ?? labelOf(code);

  static String flagOf(String code) => _flags[code] ?? '🌐';

  /// "Til" oynasi (dizayn E10.11).
  static Future<void> show(BuildContext context) {
    final bloc = context.read<LanguageBloc>();
    final current = bloc.state.languageCode;
    return showAppSheet<void>(
      context,
      builder: (sheetContext) => AppSheetBody(
        title: sheetContext.s.language,
        children: [
          for (final code in LanguageBloc.supported)
            SheetActionTile(
              leading: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: sheetContext.color.surfaceSecondary,
                  shape: BoxShape.circle,
                ),
                child: Text(flagOf(code), style: const TextStyle(fontSize: 20)),
              ),
              title: _sheetLabels[code] ?? labelOf(code),
              trailing: SheetTileTrailing.radio,
              selected: code == current,
              onTap: () {
                bloc.add(LanguageChanged(code));
                Navigator.of(sheetContext).pop();
              },
            ),
        ],
      ),
    );
  }
}
