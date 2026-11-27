/// Shrift sozlamalari.
///
/// Montserrat ilovaga qo'shilmagan bo'lsa, tizim shrifti (fallback) ishlatiladi.
/// Qo'shish uchun: `assets/fonts/` ga .ttf fayllarni qo'yib, pubspec.yaml dagi
/// `fonts:` bo'limida `family: Montserrat` deb e'lon qiling.
abstract class AppTextStyles {
  static const String fontFamily = 'Montserrat';
  static const List<String> fontFamilyFallback = ['Roboto', 'Arial'];
}
