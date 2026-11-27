import '../../src.dart';

/// Usta mutaxassisligi va xizmat yo'nalishi (dizayn: "Mutaxassislik" chiplari).
///
/// Har biri ikki xil nomga ega: mutaxassis ("Santexnik") va yo'nalish
/// ("Santexnika" — xizmat kartalarida). 3D ikonka: `context.appPngs` dan
/// ([ServiceIconBox] orqali).
enum ServiceKind {
  plumbing('Santexnik', 'Сантехник', 'Plumber', 'Santexnika', 'Сантехника', 'Plumbing'),
  electrical('Elektrik', 'Электрик', 'Electrician', 'Elektrika', 'Электрика', 'Electrical'),
  appliances('Maishiy texnika', 'Бытовая техника', 'Appliances', 'Maishiy texnika',
      'Бытовая техника', 'Appliances'),
  cleaning('Tozalash', 'Уборка', 'Cleaning', 'Tozalash', 'Уборка', 'Cleaning'),
  repair('Usta / Remont', 'Мастер / Ремонт', 'Handyman / Repair', "Ta'mirlash", 'Ремонт',
      'Repair'),
  disinfection('Dezinfeksiya', 'Дезинфекция', 'Disinfection', 'Dezinfeksiya', 'Дезинфекция',
      'Disinfection');

  final String _specUz;
  final String _specRu;
  final String _specEn;
  final String _catUz;
  final String _catRu;
  final String _catEn;

  const ServiceKind(
    this._specUz,
    this._specRu,
    this._specEn,
    this._catUz,
    this._catRu,
    this._catEn,
  );

  /// Mutaxassislik nomi: "Santexnik".
  String specialtyOf(String lang) => switch (lang) {
        'ru' => _specRu,
        'en' => _specEn,
        _ => _specUz,
      };

  /// Yo'nalish nomi: "Santexnika".
  String categoryOf(String lang) => AppLocale.pick(lang, _catUz, _catRu, _catEn);

  static ServiceKind fromName(String? name) {
    for (final kind in values) {
      if (kind.name == name) return kind;
    }
    return ServiceKind.repair;
  }
}
