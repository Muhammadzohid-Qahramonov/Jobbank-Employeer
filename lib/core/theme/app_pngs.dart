/// Rasmlar yo'llari (`assets/images/`).
///
/// 3D ikonkalar — Microsoft Fluent Emoji 3D (MIT litsenziya), mijoz ilovasi
/// (Jobbank) bilan bir xil. Widgetlarda `context.appPngs.plumbing` orqali.
abstract class AppPngs {
  static const String _services = 'assets/images/services';
  static const String _brand = 'assets/images/brand';
  static const String _categories = 'assets/images/categories';
  static const String _samples = 'assets/images/samples';

  // ==================== Xizmat kategoriyalari 3D ikonkalari ====================
  static const String airConditioner = '$_services/air_conditioner.png';
  static const String appliances = '$_services/appliances.png';
  static const String cleaning = '$_services/cleaning.png';
  static const String defaultService = '$_services/default_service.png';
  static const String disinfection = '$_services/disinfection.png';
  static const String doorsWindows = '$_services/doors_windows.png';
  static const String electrical = '$_services/electrical.png';
  static const String homeRepair = '$_services/home_repair.png';
  static const String painting = '$_services/painting.png';
  static const String plumbing = '$_services/plumbing.png';
  static const String refrigerator = '$_services/refrigerator.png';
  static const String tiling = '$_services/tiling.png';
  static const String washingMachine = '$_services/washing_machine.png';


  // ==================== Kategoriya rasmlari (dizayn: `CategoryIcon/*`, 256×256) ====================
  static const String catPlumbing = '$_categories/plumbing.jpg';
  static const String catElectrical = '$_categories/electrical.jpg';
  static const String catAppliances = '$_categories/appliances.jpg';
  static const String catCleaning = '$_categories/cleaning.jpg';
  static const String catRepair = '$_categories/repair.jpg';
  static const String catDisinfection = '$_categories/disinfection.jpg';

  // ==================== Namuna ish rasmlari (statik rejim) ====================
  static const String workSample1 = '$_samples/work_1.jpg';
  static const String workSample2 = '$_samples/work_2.jpg';
  static const String workSample3 = '$_samples/work_3.jpg';

  // ==================== Brend (rangli SVG — rang filtrisiz chiziladi) ====================
  static const String logoPin = '$_brand/logo_pin.svg';
  static const String logoMark = '$_brand/logo_mark.svg';
}
