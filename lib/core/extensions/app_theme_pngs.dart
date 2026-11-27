import '../../src.dart';

/// Rasmlar (ThemeExtension). Widgetlarda: `context.appPngs.plumbing`.
class AppThemePngs extends ThemeExtension<AppThemePngs> {
  final String airConditioner;
  final String appliances;
  final String cleaning;
  final String defaultService;
  final String disinfection;
  final String doorsWindows;
  final String electrical;
  final String homeRepair;
  final String painting;
  final String plumbing;
  final String workSample3;
  final String workSample2;
  final String workSample1;
  final String catDisinfection;
  final String catRepair;
  final String catCleaning;
  final String catAppliances;
  final String catElectrical;
  final String catPlumbing;
  final String refrigerator;
  final String tiling;
  final String washingMachine;
  final String logoPin;
  final String logoMark;

  const AppThemePngs({
    required this.airConditioner,
    required this.appliances,
    required this.cleaning,
    required this.defaultService,
    required this.disinfection,
    required this.doorsWindows,
    required this.electrical,
    required this.homeRepair,
    required this.painting,
    required this.plumbing,
    required this.workSample3,
    required this.workSample2,
    required this.workSample1,
    required this.catDisinfection,
    required this.catRepair,
    required this.catCleaning,
    required this.catAppliances,
    required this.catElectrical,
    required this.catPlumbing,
    required this.refrigerator,
    required this.tiling,
    required this.washingMachine,
    required this.logoPin,
    required this.logoMark,
  });

  factory AppThemePngs.value() => const AppThemePngs(
        airConditioner: AppPngs.airConditioner,
        appliances: AppPngs.appliances,
        cleaning: AppPngs.cleaning,
        defaultService: AppPngs.defaultService,
        disinfection: AppPngs.disinfection,
        doorsWindows: AppPngs.doorsWindows,
        electrical: AppPngs.electrical,
        homeRepair: AppPngs.homeRepair,
        painting: AppPngs.painting,
        plumbing: AppPngs.plumbing,
        workSample3: AppPngs.workSample3,
        workSample2: AppPngs.workSample2,
        workSample1: AppPngs.workSample1,
        catDisinfection: AppPngs.catDisinfection,
        catRepair: AppPngs.catRepair,
        catCleaning: AppPngs.catCleaning,
        catAppliances: AppPngs.catAppliances,
        catElectrical: AppPngs.catElectrical,
        catPlumbing: AppPngs.catPlumbing,
        refrigerator: AppPngs.refrigerator,
        tiling: AppPngs.tiling,
        washingMachine: AppPngs.washingMachine,
        logoPin: AppPngs.logoPin,
        logoMark: AppPngs.logoMark,
      );

  @override
  AppThemePngs copyWith({
    String? airConditioner,
    String? appliances,
    String? cleaning,
    String? defaultService,
    String? disinfection,
    String? doorsWindows,
    String? electrical,
    String? homeRepair,
    String? painting,
    String? plumbing,
    String? workSample3,
    String? workSample2,
    String? workSample1,
    String? catDisinfection,
    String? catRepair,
    String? catCleaning,
    String? catAppliances,
    String? catElectrical,
    String? catPlumbing,
    String? refrigerator,
    String? tiling,
    String? washingMachine,
    String? logoPin,
    String? logoMark,
  }) {
    return AppThemePngs(
      airConditioner: airConditioner ?? this.airConditioner,
      appliances: appliances ?? this.appliances,
      cleaning: cleaning ?? this.cleaning,
      defaultService: defaultService ?? this.defaultService,
      disinfection: disinfection ?? this.disinfection,
      doorsWindows: doorsWindows ?? this.doorsWindows,
      electrical: electrical ?? this.electrical,
      homeRepair: homeRepair ?? this.homeRepair,
      painting: painting ?? this.painting,
      plumbing: plumbing ?? this.plumbing,
      workSample3: workSample3 ?? this.workSample3,
      workSample2: workSample2 ?? this.workSample2,
      workSample1: workSample1 ?? this.workSample1,
      catDisinfection: catDisinfection ?? this.catDisinfection,
      catRepair: catRepair ?? this.catRepair,
      catCleaning: catCleaning ?? this.catCleaning,
      catAppliances: catAppliances ?? this.catAppliances,
      catElectrical: catElectrical ?? this.catElectrical,
      catPlumbing: catPlumbing ?? this.catPlumbing,
      refrigerator: refrigerator ?? this.refrigerator,
      tiling: tiling ?? this.tiling,
      washingMachine: washingMachine ?? this.washingMachine,
      logoPin: logoPin ?? this.logoPin,
      logoMark: logoMark ?? this.logoMark,
    );
  }

  @override
  AppThemePngs lerp(covariant ThemeExtension<AppThemePngs>? other, double t) =>
      t < 0.5 ? this : (other is AppThemePngs ? other : this);
}
