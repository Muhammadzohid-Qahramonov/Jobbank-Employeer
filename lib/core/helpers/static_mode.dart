/// STATIK REJIM — backendsiz namuna ma'lumotlar bilan ishlash (dizayn ko'rigi,
/// demo). Standart holatda o'chiq: ilova mobil API (`/api/mobile/v1`) bilan
/// ishlaydi.
///
/// Yoqish: `flutter run --dart-define=STATIC_MODE=true`.
///
/// API'da hali yo'q bo'limlar (ish jadvali, bir nechta tuman, daromad
/// hisoboti, MyID) har doim statik ishlaydi — ular [StaticMode.delay] dan
/// foydalanadi va `// API:` izohida kutilayotgan endpoint yozilgan.
abstract class StaticMode {
  static const bool enabled = bool.fromEnvironment('STATIC_MODE');

  /// Real so'rovga o'xshab ko'rinishi uchun qisqa kechikish (yuklanish holati).
  static Future<void> delay([int milliseconds = 600]) =>
      Future<void>.delayed(Duration(milliseconds: milliseconds));
}
