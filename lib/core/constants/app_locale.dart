import '../../src.dart';

/// Ilovaning joriy tili. Backend ma'lumotlari uch tilda keladi
/// (title_uz / title_ru / title_en), shu sabab entity'lar matnni
/// shu qiymatga qarab tanlaydi.
///
/// Hozircha oddiy global holder. Keyinchalik easy_localization bilan
/// bog'lab, til almashganda `AppLocale.current` ni yangilash kifoya.
class AppLocale {
  AppLocale._();

  static const String uz = 'uz';

  /// O'zbek tili, kirill yozuvi (dizayn E10.11). Matnlar lotin yozuvidan
  /// avtomatik o'giriladi ([UzCyrillic]); backendga `uz` sifatida yuboriladi.
  static const String uzCyrl = 'uz_Cyrl';
  static const String ru = 'ru';
  static const String en = 'en';

  static String current = uz;

  /// Til bo'yicha matnni tanlaydi (kirill — lotin matnidan o'giriladi).
  static String pick(String lang, String uz, String ru, String en) {
    switch (lang) {
      case AppLocale.ru:
        return ru;
      case AppLocale.en:
        return en;
      case AppLocale.uzCyrl:
        return UzCyrillic.convert(uz);
      default:
        return uz;
    }
  }
}
