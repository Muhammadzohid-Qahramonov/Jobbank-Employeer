import "package:flutter/cupertino.dart";
import "../../src.dart";

/// Ilova temasi (Jobbank Usta). Yorug' rejim mijoz ilovasi (Jobbank) bilan
/// bir xil; tungi rejim ranglari Usta dizaynidan (Figma: E00–E08 Dark).
///
/// Ilova temasi. Ranglar [AppColors] palitrasidan, rejimga bog'liq qiymatlar
/// esa ThemeExtension'lar orqali widgetlarga beriladi:
///   * `context.color`        → [AppThemeColors]
///   * `context.appTextTheme` → [AppTextTheme]
///   * `context.radius`       → [AppThemeRadius]
///   * `context.appSvgs`      → [AppThemeSvgs]
///   * `context.appPngs`      → [AppThemePngs]
abstract class AppTheme {
  static ThemeData light = ThemeData(
    brightness: Brightness.light,
    extensions: [
      AppThemeColors.light(),
      AppThemeSvgs.light(),
      AppTextTheme.light(),
      AppThemeRadius.value(),
      AppThemePngs.value(),
    ],

    // Ilovaning asosiy rangi (brand color)
    primaryColor: AppColors.c2563EB,
    primaryColorLight: AppColors.cE8EFFE,
    primaryColorDark: AppColors.c1D4ED8,

    // Material yuzalarining fon rangi
    canvasColor: AppColors.cFFFFFF,

    // Butun ekranning orqa fon rangi (Scaffold uchun)
    scaffoldBackgroundColor: AppColors.cFFFFFF,

    // Cardlar orqa fon rangi
    cardColor: AppColors.cFFFFFF,

    // Divider (chiziq) rangi
    dividerColor: AppColors.cE5E7EB,

    // InkWell bosilganda yaltirab ko‘rinadigan rang
    splashColor: AppColors.c2563EB.newWithOpacity(.10),
    highlightColor: AppColors.c2563EB.newWithOpacity(.05),
    hoverColor: AppColors.cE8EFFE,
    focusColor: AppColors.cE8EFFE,
    // Silliq to'lqin (InkSplash dan yumshoqroq va tezroq).
    splashFactory: InkRipple.splashFactory,

    // Disable bo‘lgan (o‘chirilgan) widget rangi
    disabledColor: AppColors.c9CA3AF,

    // TextField hint ranglari uchun
    hintColor: AppColors.c9CA3AF,

    // Shadow (soyalar) rangi
    shadowColor: AppColors.c000000.newWithOpacity(.08),

    // --- TEXTLAR UCHUN ---
    fontFamily: AppTextStyles.fontFamily,
    fontFamilyFallback: AppTextStyles.fontFamilyFallback,

    textTheme: AppTextTheme.light().material,

    // AppBar ichidagi textlar uchun primary text theme
    primaryTextTheme: AppTextTheme.light().material,

    typography: Typography.material2021(),

    // --- ICONLAR UCHUN ---
    iconTheme: IconThemeData(size: 24, opacity: 1.0, color: AppColors.c111827),
    primaryIconTheme: IconThemeData(color: AppColors.c2563EB, size: 24),

    // Orqaga / yopish tugmalari — Material o'rniga ilovaning SVG ikonkalari
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) => AppSvgIcon(context.appSvgs.arrowLeft),
      closeButtonIconBuilder: (context) => AppSvgIcon(context.appSvgs.closeSmall),
    ),

    // --- TEXT FIELD & INPUT UCHUN ---
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cFFFFFF,
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: AppThemeRadius.value().textField,
        borderSide: BorderSide(color: AppColors.cE5E7EB, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppThemeRadius.value().textField,
        borderSide: BorderSide(color: AppColors.cE5E7EB, width: 1),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: AppThemeRadius.value().textField,
        borderSide: BorderSide(color: AppColors.cE5E7EB.newWithOpacity(.6), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppThemeRadius.value().textField,
        borderSide: BorderSide(color: AppColors.c2563EB, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppThemeRadius.value().textField,
        borderSide: BorderSide(color: AppColors.cDC2626, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppThemeRadius.value().textField,
        borderSide: BorderSide(color: AppColors.cDC2626, width: 1.5),
      ),
      labelStyle: AppTextTheme.light().titleSmall.copyWith(color: AppColors.c6B7280),
      hintStyle: AppTextTheme.light().mediumCaption,
      prefixIconColor: AppColors.c6B7280,
      suffixIconColor: AppColors.c6B7280,
      errorMaxLines: 3,
      // maxWidth berilmaydi: prefiks kengroq bo'lishi mumkin (masalan, 🇺🇿 +998).
      suffixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 44),
      prefixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 44),
    ),

    // Matnni select qilganda highlight bo'ladigan ranglar
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.c2563EB,
      selectionHandleColor: AppColors.c2563EB,
      selectionColor: AppColors.c2563EB.newWithOpacity(.3),
    ),

    // Tooltip (ustiga olib borganda chiqadigan matnlar)
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.c111827,
        borderRadius: AppThemeRadius.value().small,
      ),
      textStyle: AppTextTheme.light().caption.copyWith(color: AppColors.cFFFFFF),
    ),

    // SnackBar uchun default style
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      contentTextStyle: AppTextTheme.light().bodyMedium.copyWith(color: AppColors.cFFFFFF),
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
    ),

    // AppBar styling — fondan biroz to'qroq, ajralib turadi
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.cF1F5F9,
      foregroundColor: AppColors.c111827,
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: true,
      titleTextStyle: AppTextTheme.light().appBarTitle,
      iconTheme: IconThemeData(color: AppColors.c111827, size: 24),
      actionsIconTheme: IconThemeData(color: AppColors.c111827, size: 24),
    ),

    // --- ELEVATED BUTTON ---
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.c2563EB,
        foregroundColor: AppColors.cFFFFFF,
        disabledBackgroundColor: AppColors.c2563EB.newWithOpacity(.5),
        disabledForegroundColor: AppColors.cFFFFFF.newWithOpacity(.7),
        elevation: 0,
        minimumSize: Size(64, 50),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
        textStyle: AppTextTheme.light().button,
      ),
    ),

    // --- FILLED BUTTON ---
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
        textStyle: AppTextTheme.light().labelLarge,
      ),
    ),

    // --- TEXT BUTTON ---
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.c2563EB,
        textStyle: AppTextTheme.light().textNavigation,
      ),
    ),

    // --- OUTLINED BUTTON ---
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.c2563EB,
        side: BorderSide(color: AppColors.c2563EB, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
        textStyle: AppTextTheme.light().labelLarge,
      ),
    ),

    // --- FLOATING ACTION BUTTON ---
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 4,
      shape: CircleBorder(),
      backgroundColor: AppColors.c2563EB,
      foregroundColor: AppColors.cFFFFFF,
    ),

    // --- PROGRESS ---
    progressIndicatorTheme: ProgressIndicatorThemeData(color: AppColors.c2563EB),

    // --- CHECKBOX ---
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      side: BorderSide(width: 1.5, color: AppColors.c9CA3AF),
    ),

    // --- SWITCH ---
    switchTheme: SwitchThemeData(
      thumbIcon: WidgetStateProperty.all(Icon(Icons.circle)),
    ),

    // --- SLIDER ---
    sliderTheme: SliderThemeData(
      trackHeight: 4,
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10),
    ),

    // --- TABBAR ---
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.c2563EB,
      labelStyle: AppTextTheme.light().titleSmall,
      unselectedLabelColor: AppColors.c6B7280,
      unselectedLabelStyle: AppTextTheme.light().bodyMedium,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorColor: AppColors.c2563EB,
      dividerColor: AppColors.transparent,
    ),

    // --- CHIP ---
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.cFFFFFF,
      selectedColor: AppColors.c2563EB,
      side: BorderSide(color: AppColors.cE5E7EB),
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().chip),
      labelStyle: AppTextTheme.light().chip,
      secondaryLabelStyle: AppTextTheme.light().chip.copyWith(color: AppColors.cFFFFFF),
      iconTheme: IconThemeData(color: AppColors.c6B7280, size: 18),
      showCheckmark: false,
    ),

    // --- BOTTOM NAV BAR ---
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.cFFFFFF,
      selectedItemColor: AppColors.c2563EB,
      unselectedItemColor: AppColors.c6B7280,
      selectedLabelStyle: AppTextTheme.light().navLabel.copyWith(color: AppColors.c2563EB),
      unselectedLabelStyle: AppTextTheme.light().navLabel,
      elevation: 8,
    ),

    // --- DIALOG ---
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.cFFFFFF,
      surfaceTintColor: AppColors.transparent,
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().dialog),
      titleTextStyle: AppTextTheme.light().headlineSmall,
      contentTextStyle: AppTextTheme.light().bodyMedium,
    ),

    // --- BOTTOM SHEET ---
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.cFFFFFF,
      surfaceTintColor: AppColors.transparent,
      dragHandleColor: AppColors.cE5E7EB,
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().sheet),
    ),

    // --- POPUP MENU (uch nuqtalik menyu) ---
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.cFFFFFF,
      surfaceTintColor: AppColors.transparent,
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
      textStyle: AppTextTheme.light().bodyMedium,
    ),

    // --- DRAWER ---
    drawerTheme: DrawerThemeData(backgroundColor: AppColors.cFFFFFF, elevation: 4),

    // --- LIST TILE ---
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      iconColor: AppColors.c2563EB,
      textColor: AppColors.c111827,
    ),

    // --- EXPANSION TILE ---
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: AppColors.c2563EB,
      collapsedIconColor: AppColors.c6B7280,
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
    ),

    // --- DIVIDER ---
    dividerTheme: DividerThemeData(color: AppColors.cE5E7EB, thickness: 1, space: 1),

    // --- SCROLLBAR ---
    scrollbarTheme: ScrollbarThemeData(
      radius: Radius.circular(8),
      thickness: WidgetStateProperty.all(6),
    ),

    // --- CARD ---
    cardTheme: CardThemeData(
      color: AppColors.cFFFFFF,
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppThemeRadius.value().card,
        side: BorderSide(color: AppColors.cE5E7EB),
      ),
      margin: EdgeInsets.zero,
    ),

    // --- BADGE ---
    badgeTheme: BadgeThemeData(
      backgroundColor: AppColors.cDC2626,
      textColor: AppColors.cFFFFFF,
    ),

    // --- MENU (Material3) ---
    menuTheme: MenuThemeData(
      style: MenuStyle(
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
        ),
      ),
    ),

    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.light,
      seedColor: AppColors.c2563EB,
      primary: AppColors.c2563EB,
      onPrimary: AppColors.cFFFFFF,
      primaryContainer: AppColors.cE8EFFE,
      onPrimaryContainer: AppColors.c2563EB,

      //!Secondary
      secondary: AppColors.c2563EB,
      onSecondary: AppColors.cFFFFFF,
      secondaryContainer: AppColors.cE8EFFE,
      onSecondaryContainer: AppColors.c2563EB,

      //!Surface
      surface: AppColors.cFFFFFF,
      onSurface: AppColors.c111827,
      onSurfaceVariant: AppColors.c6B7280,
      surfaceContainerHighest: AppColors.cF3F4F6,
      outline: AppColors.cE5E7EB,
      outlineVariant: AppColors.cE5E7EB,

      //!Error
      error: AppColors.cDC2626,
      onError: AppColors.cFFFFFF,
    ),
    useMaterial3: true,

    // --- BOSISH HUDUDI ---
    materialTapTargetSize: MaterialTapTargetSize.padded,

    // --- PAGE ANIMATSIYALAR ---
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),

    // --- SCROLL BEHAVIOR ---
    platform: TargetPlatform.iOS,
    applyElevationOverlayColor: true,
  );

  static ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    extensions: [
      AppThemeColors.dark(),
      AppThemeSvgs.dark(),
      AppTextTheme.dark(),
      AppThemeRadius.value(),
      AppThemePngs.value(),
    ],

    // Ilovaning asosiy rangi (brand color)
    primaryColor: AppColors.c3B82F6,
    primaryColorLight: AppColors.c1E3563,
    primaryColorDark: AppColors.c1D4ED8,

    // Material yuzalarining fon rangi
    canvasColor: AppColors.c1A2436,

    // Butun ekranning orqa fon rangi (Scaffold uchun)
    scaffoldBackgroundColor: AppColors.c0A0F1C,

    // Cardlar orqa fon rangi
    cardColor: AppColors.c1A2436,

    // Divider (chiziq) rangi
    dividerColor: AppColors.c334360,

    // InkWell bosilganda yaltirab ko‘rinadigan rang
    splashColor: AppColors.c3B82F6.newWithOpacity(.14),
    highlightColor: AppColors.cFFFFFF.newWithOpacity(.04),
    hoverColor: AppColors.c1E3563,
    focusColor: AppColors.c1E3563,
    // Silliq to'lqin (InkSplash dan yumshoqroq va tezroq).
    splashFactory: InkRipple.splashFactory,

    // Disable bo‘lgan (o‘chirilgan) widget rangi
    disabledColor: AppColors.c64748B,

    // TextField hint ranglari uchun
    hintColor: AppColors.c64748B,

    // Shadow (soyalar) rangi
    shadowColor: AppColors.c000000.newWithOpacity(.4),

    // --- TEXTLAR UCHUN ---
    fontFamily: AppTextStyles.fontFamily,
    fontFamilyFallback: AppTextStyles.fontFamilyFallback,

    textTheme: AppTextTheme.dark().material,

    // AppBar ichidagi textlar uchun primary text theme
    primaryTextTheme: AppTextTheme.dark().material,

    typography: Typography.material2021(),

    // --- ICONLAR UCHUN ---
    iconTheme: IconThemeData(size: 24, opacity: 1.0, color: AppColors.cF1F5F9),
    primaryIconTheme: IconThemeData(color: AppColors.c3B82F6, size: 24),

    // Orqaga / yopish tugmalari — Material o'rniga ilovaning SVG ikonkalari
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) => AppSvgIcon(context.appSvgs.arrowLeft),
      closeButtonIconBuilder: (context) => AppSvgIcon(context.appSvgs.closeSmall),
    ),

    // --- TEXT FIELD & INPUT UCHUN ---
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.c1A2436,
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: AppThemeRadius.value().textField,
        borderSide: BorderSide(color: AppColors.c334360, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppThemeRadius.value().textField,
        borderSide: BorderSide(color: AppColors.c334360, width: 1),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: AppThemeRadius.value().textField,
        borderSide: BorderSide(color: AppColors.c334360.newWithOpacity(.6), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppThemeRadius.value().textField,
        borderSide: BorderSide(color: AppColors.c3B82F6, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppThemeRadius.value().textField,
        borderSide: BorderSide(color: AppColors.cF87171, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppThemeRadius.value().textField,
        borderSide: BorderSide(color: AppColors.cF87171, width: 1.5),
      ),
      labelStyle: AppTextTheme.dark().titleSmall.copyWith(color: AppColors.c94A3B8),
      hintStyle: AppTextTheme.dark().mediumCaption,
      prefixIconColor: AppColors.c94A3B8,
      suffixIconColor: AppColors.c94A3B8,
      errorMaxLines: 3,
      // maxWidth berilmaydi: prefiks kengroq bo'lishi mumkin (masalan, 🇺🇿 +998).
      suffixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 44),
      prefixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 44),
    ),

    // Matnni select qilganda highlight bo'ladigan ranglar
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.c3B82F6,
      selectionHandleColor: AppColors.c3B82F6,
      selectionColor: AppColors.c3B82F6.newWithOpacity(.3),
    ),

    // Tooltip (ustiga olib borganda chiqadigan matnlar)
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.c253149,
        borderRadius: AppThemeRadius.value().small,
      ),
      textStyle: AppTextTheme.dark().caption.copyWith(color: AppColors.cF1F5F9),
    ),

    // SnackBar uchun default style
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      contentTextStyle: AppTextTheme.dark().bodyMedium.copyWith(color: AppColors.cFFFFFF),
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
    ),

    // AppBar styling — fondan biroz to'qroq, ajralib turadi
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.c121A2B,
      foregroundColor: AppColors.cF1F5F9,
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: true,
      titleTextStyle: AppTextTheme.dark().appBarTitle,
      iconTheme: IconThemeData(color: AppColors.cF1F5F9, size: 24),
      actionsIconTheme: IconThemeData(color: AppColors.cF1F5F9, size: 24),
    ),

    // --- ELEVATED BUTTON ---
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.c3B82F6,
        foregroundColor: AppColors.cFFFFFF,
        disabledBackgroundColor: AppColors.c3B82F6.newWithOpacity(.5),
        disabledForegroundColor: AppColors.cFFFFFF.newWithOpacity(.7),
        elevation: 0,
        minimumSize: Size(64, 50),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
        textStyle: AppTextTheme.dark().button,
      ),
    ),

    // --- FILLED BUTTON ---
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
        textStyle: AppTextTheme.dark().labelLarge,
      ),
    ),

    // --- TEXT BUTTON ---
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.c3B82F6,
        textStyle: AppTextTheme.dark().textNavigation,
      ),
    ),

    // --- OUTLINED BUTTON ---
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.c3B82F6,
        side: BorderSide(color: AppColors.c3B82F6, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
        textStyle: AppTextTheme.dark().labelLarge,
      ),
    ),

    // --- FLOATING ACTION BUTTON ---
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 4,
      shape: CircleBorder(),
      backgroundColor: AppColors.c3B82F6,
      foregroundColor: AppColors.cFFFFFF,
    ),

    // --- PROGRESS ---
    progressIndicatorTheme: ProgressIndicatorThemeData(color: AppColors.c3B82F6),

    // --- CHECKBOX ---
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      side: BorderSide(width: 1.5, color: AppColors.c64748B),
    ),

    // --- SWITCH ---
    switchTheme: SwitchThemeData(
      thumbIcon: WidgetStateProperty.all(Icon(Icons.circle)),
    ),

    // --- SLIDER ---
    sliderTheme: SliderThemeData(
      trackHeight: 4,
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10),
    ),

    // --- TABBAR ---
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.c3B82F6,
      labelStyle: AppTextTheme.dark().titleSmall,
      unselectedLabelColor: AppColors.c94A3B8,
      unselectedLabelStyle: AppTextTheme.dark().bodyMedium,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorColor: AppColors.c3B82F6,
      dividerColor: AppColors.transparent,
    ),

    // --- CHIP ---
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.c1A2436,
      selectedColor: AppColors.c3B82F6,
      side: BorderSide(color: AppColors.c334360),
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().chip),
      labelStyle: AppTextTheme.dark().chip,
      secondaryLabelStyle: AppTextTheme.dark().chip.copyWith(color: AppColors.cFFFFFF),
      iconTheme: IconThemeData(color: AppColors.c94A3B8, size: 18),
      showCheckmark: false,
    ),

    // --- BOTTOM NAV BAR ---
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.c1A2436,
      selectedItemColor: AppColors.c3B82F6,
      unselectedItemColor: AppColors.c94A3B8,
      selectedLabelStyle: AppTextTheme.dark().navLabel.copyWith(color: AppColors.c3B82F6),
      unselectedLabelStyle: AppTextTheme.dark().navLabel,
      elevation: 8,
    ),

    // --- DIALOG ---
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.c1A2436,
      surfaceTintColor: AppColors.transparent,
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().dialog),
      titleTextStyle: AppTextTheme.dark().headlineSmall,
      contentTextStyle: AppTextTheme.dark().bodyMedium,
    ),

    // --- BOTTOM SHEET ---
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.c1A2436,
      surfaceTintColor: AppColors.transparent,
      dragHandleColor: AppColors.c334360,
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().sheet),
    ),

    // --- POPUP MENU (uch nuqtalik menyu) ---
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.c1A2436,
      surfaceTintColor: AppColors.transparent,
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
      textStyle: AppTextTheme.dark().bodyMedium,
    ),

    // --- DRAWER ---
    drawerTheme: DrawerThemeData(backgroundColor: AppColors.c1A2436, elevation: 4),

    // --- LIST TILE ---
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      iconColor: AppColors.c3B82F6,
      textColor: AppColors.cF1F5F9,
    ),

    // --- EXPANSION TILE ---
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: AppColors.c3B82F6,
      collapsedIconColor: AppColors.c94A3B8,
      shape: RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
    ),

    // --- DIVIDER ---
    dividerTheme: DividerThemeData(color: AppColors.c334360, thickness: 1, space: 1),

    // --- SCROLLBAR ---
    scrollbarTheme: ScrollbarThemeData(
      radius: Radius.circular(8),
      thickness: WidgetStateProperty.all(6),
    ),

    // --- CARD ---
    cardTheme: CardThemeData(
      color: AppColors.c1A2436,
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppThemeRadius.value().card,
        side: BorderSide(color: AppColors.c334360),
      ),
      margin: EdgeInsets.zero,
    ),

    // --- BADGE ---
    badgeTheme: BadgeThemeData(
      backgroundColor: AppColors.cF87171,
      textColor: AppColors.cFFFFFF,
    ),

    // --- MENU (Material3) ---
    menuTheme: MenuThemeData(
      style: MenuStyle(
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: AppThemeRadius.value().button),
        ),
      ),
    ),

    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.dark,
      seedColor: AppColors.c2563EB,
      primary: AppColors.c3B82F6,
      onPrimary: AppColors.cFFFFFF,
      primaryContainer: AppColors.c1E3563,
      onPrimaryContainer: AppColors.c3B82F6,

      //!Secondary
      secondary: AppColors.c3B82F6,
      onSecondary: AppColors.cFFFFFF,
      secondaryContainer: AppColors.c1E3563,
      onSecondaryContainer: AppColors.c3B82F6,

      //!Surface
      surface: AppColors.c1A2436,
      onSurface: AppColors.cF1F5F9,
      onSurfaceVariant: AppColors.c94A3B8,
      surfaceContainerHighest: AppColors.c253149,
      outline: AppColors.c334360,
      outlineVariant: AppColors.c334360,

      //!Error
      error: AppColors.cF87171,
      onError: AppColors.cFFFFFF,
    ),
    useMaterial3: true,

    // --- BOSISH HUDUDI ---
    materialTapTargetSize: MaterialTapTargetSize.padded,

    // --- PAGE ANIMATSIYALAR ---
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),

    // --- SCROLL BEHAVIOR ---
    platform: TargetPlatform.iOS,
    applyElevationOverlayColor: true,
  );
}
