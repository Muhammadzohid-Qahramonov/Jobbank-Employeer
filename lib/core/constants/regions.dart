import '../../src.dart';

/// Viloyat / shahar (dizayn E1.5). Hozircha faqat Toshkent shahri ochiq,
/// qolganlari — "Tez orada".
class Region {
  final String slug;
  final String uz;
  final String ru;
  final String en;

  /// `false` — ro'yxatda o'chiq ko'rinadi ("Tez orada").
  final bool available;

  const Region(this.slug, this.uz, this.ru, this.en, {this.available = false});

  String nameOf(String lang) => AppLocale.pick(lang, uz, ru, en);
}

abstract class Regions {
  static const Region tashkentCity =
      Region('toshkent-shahri', 'Toshkent shahri', 'город Ташкент', 'Tashkent city', available: true);

  static const List<Region> all = [
    tashkentCity,
    Region('toshkent-viloyati', 'Toshkent viloyati', 'Ташкентская область', 'Tashkent region'),
    Region('samarqand', 'Samarqand viloyati', 'Самаркандская область', 'Samarkand region'),
    Region('buxoro', 'Buxoro viloyati', 'Бухарская область', 'Bukhara region'),
    Region('fargona', "Farg'ona viloyati", 'Ферганская область', 'Fergana region'),
    Region('andijon', 'Andijon viloyati', 'Андижанская область', 'Andijan region'),
  ];

  static Region bySlug(String? slug) {
    for (final region in all) {
      if (region.slug == slug) return region;
    }
    return tashkentCity;
  }
}
