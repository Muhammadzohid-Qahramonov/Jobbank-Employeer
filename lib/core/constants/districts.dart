import '../../src.dart';

/// Toshkent shahri tumanlari (dizayn E1.4 / E5.2 — alifbo tartibida,
/// "tumani" so'zisiz). `slug` backendga yuboriladi.
class District {
  final String slug;
  final String uz;
  final String ru;
  final String en;

  const District(this.slug, this.uz, this.ru, this.en);

  String nameOf(String lang) => AppLocale.pick(lang, uz, ru, en);
}

abstract class Districts {
  static const List<District> all = [
    District('bektemir', 'Bektemir', 'Бектемир', 'Bektemir'),
    District('chilonzor', 'Chilonzor', 'Чиланзар', 'Chilanzar'),
    District('mirobod', 'Mirobod', 'Мирабад', 'Mirabad'),
    District('mirzo-ulugbek', "Mirzo Ulug'bek", 'Мирзо-Улугбек', 'Mirzo Ulugbek'),
    District('olmazor', 'Olmazor', 'Алмазар', 'Almazar'),
    District('sergeli', 'Sergeli', 'Сергели', 'Sergeli'),
    District('shayxontohur', 'Shayxontohur', 'Шайхантахур', 'Shaykhantakhur'),
    District('uchtepa', 'Uchtepa', 'Учтепа', 'Uchtepa'),
    District('yakkasaroy', 'Yakkasaroy', 'Яккасарай', 'Yakkasaray'),
    District('yashnobod', 'Yashnobod', 'Яшнабад', 'Yashnobod'),
    District('yangihayot', 'Yangihayot', 'Янгихаёт', 'Yangihayot'),
    District('yunusobod', 'Yunusobod', 'Юнусабад', 'Yunusabad'),
  ];

  static District? bySlug(String? slug) {
    if (slug == null || slug.isEmpty) return null;
    for (final district in all) {
      if (district.slug == slug) return district;
    }
    return null;
  }
}
