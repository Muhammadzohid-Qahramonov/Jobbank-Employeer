import 'dart:ui' as ui;

import '../../src.dart';

/// "Liquid Glass" (iOS 26 uslubidagi) shisha sirt — navigatsiya qatlami uchun:
/// pastki menyu, "+" tugma, bottom sheet, qidiruv paneli, suzuvchi tugmalar.
///
/// Tarkibi (pastdan yuqoriga):
/// 1. ortidagi kontent xiralashtiriladi ([blur]) va biroz to'yintiriladi;
/// 2. yarim shaffof rang ([tint], standart — mavzuning `surface` rangi);
/// 3. yuqoridan tushadigan yumshoq yorug'lik (oq gradient);
/// 4. yaltiroq chegara: yuqori-chapda yorqin, pastda deyarli ko'rinmas.
///
/// Kontent ortidan o'tadigan joylarda ishlating (blur ko'rinishi uchun).
/// Ro'yxat kartalari kabi ko'p takrorlanadigan elementlarga qo'ymang —
/// har bir blur GPU'ni yuklaydi.
class GlassSurface extends StatelessWidget {
  final Widget child;

  /// Burchaklar (doira uchun [circle] = true).
  final BorderRadius borderRadius;
  final bool circle;

  /// Rang ustidan. Berilmasa — mavzuning `surface` rangi.
  final Color? tint;

  /// Shaffoflik: 0 — to'liq shaffof, 1 — to'liq rang (o'qilishi uchun
  /// matnli sheet'larda yuqoriroq).
  final double opacity;

  final double blur;

  /// Tashqi yumshoq soya.
  final bool shadow;

  final EdgeInsetsGeometry? padding;

  /// Yaltiroq chegara (navigation bar fonida — yo'q).
  final bool rim;

  /// Butun ilovadagi shisha zichligi: har bir sirtning [opacity] si shunga
  /// ko'paytiriladi. 0.5 — 50% shaffofroq (iOS 26 dagidek ochiq shisha),
  /// mijoz ilovasi bilan bir xil. Pastki menyu (`liquidum`) alohida:
  /// `UstaBottomNav` dagi `GlassDecoration`.
  static const double density = 0.5;

  /// Ekrandagi native ko'rinishlar (Yandex xarita) soni. Flutter ularni
  /// shisha ortida xiralashtira olmaydi (`BackdropFilter` native view'ni
  /// ko'rmaydi): xarita xiralashmasdan ko'rinadi, xiralashtirish esa qora dog'
  /// bo'lib chiqadi. Shu payt sheetlar to'liq rangli, boshqa shishalar —
  /// xiralashtirishsiz chiziladi. [NativeViewMark] boshqaradi.
  static final ValueNotifier<int> nativeViews = ValueNotifier<int>(0);

  /// Sheet foni ([GlassSurface.sheet]).
  final bool _sheet;

  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.circle = false,
    this.tint,
    this.opacity = 0.62,
    this.blur = 18,
    this.shadow = true,
    this.padding,
    this.rim = true,
  }) : _sheet = false;

  /// Bottom sheet uchun: matn o'qilishi uchun zichroq.
  const GlassSurface.sheet({
    super.key,
    required this.child,
    required this.borderRadius,
    this.tint,
    this.padding,
  })  : circle = false,
        opacity = 0.86,
        blur = 26,
        shadow = false,
        rim = true,
        _sheet = true;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final base = tint ?? context.color.surface;
    // Ortida xarita bor — xiralashtirish ishlamaydi (qora dog'): sheet to'liq
    // rangli, qolganlar xiralashtirishsiz.
    final overNative = nativeViews.value > 0;
    final blur = overNative ? 0.0 : this.blur;
    final fill = overNative && _sheet
        ? base
        : base.withValues(alpha: (opacity * density).clamp(0.0, 1.0));
    final radius = circle ? null : borderRadius;
    final shape = circle ? BoxShape.circle : BoxShape.rectangle;

    Widget content = padding == null ? child : Padding(padding: padding!, child: child);

    final glass = Stack(
      fit: StackFit.passthrough,
      children: [
        // 1–2. Blur + to'yintirish va yarim shaffof rang. `blur: 0` — faqat
        // rang (scroll bilan birga harakatlanadigan elementlar uchun: blur har
        // kadrda qayta hisoblanmaydi).
        Positioned.fill(
          child: blur <= 0
              ? ColoredBox(color: fill)
              : BackdropFilter(
                  filter: ui.ImageFilter.compose(
                    outer: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur, tileMode: ui.TileMode.mirror),
                    inner: ui.ColorFilter.matrix(_saturation(dark ? 1.4 : 1.6)),
                  ),
                  child: ColoredBox(color: fill),
                ),
        ),
        // 3. Yuqoridan tushadigan yorug'lik.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: shape,
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [
                    AppColors.cFFFFFF.withValues(alpha: (dark ? 0.10 : 0.35) * density),
                    AppColors.cFFFFFF.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        content,
        // 4. Yaltiroq chegara.
        if (rim)
          Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _GlassRimPainter(
                circle: circle,
                borderRadius: borderRadius,
                dark: dark,
              ),
            ),
          ),
        ),
      ],
    );

    final clipped = circle
        ? ClipOval(child: glass)
        : ClipRRect(borderRadius: borderRadius, child: glass);

    if (!shadow) return clipped;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AppColors.c0F1729.withValues(alpha: dark ? 0.35 : 0.10),
            blurRadius: 24,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: clipped,
    );
  }

  /// To'yinganlik matritsasi (ortidagi ranglar shisha orqali jonliroq).
  static List<double> _saturation(double s) {
    const r = 0.2126, g = 0.7152, b = 0.0722;
    final i = 1 - s;
    return [
      r * i + s, g * i, b * i, 0, 0,
      r * i, g * i + s, b * i, 0, 0,
      r * i, g * i, b * i + s, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }
}

/// Shishaning chetidagi nur: yuqori-chapda yorqin, pastki-o'ngda xira.
class _GlassRimPainter extends CustomPainter {
  final bool circle;
  final BorderRadius borderRadius;
  final bool dark;

  const _GlassRimPainter({required this.circle, required this.borderRadius, required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.cFFFFFF.withValues(alpha: dark ? 0.35 : 0.85),
          AppColors.cFFFFFF.withValues(alpha: dark ? 0.06 : 0.20),
          AppColors.cFFFFFF.withValues(alpha: dark ? 0.14 : 0.45),
        ],
        stops: const [0, 0.55, 1],
      ).createShader(rect);
    final inset = rect.deflate(0.5);
    if (circle) {
      canvas.drawOval(inset, paint);
    } else {
      canvas.drawRRect(borderRadius.toRRect(inset), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GlassRimPainter old) =>
      old.circle != circle || old.borderRadius != borderRadius || old.dark != dark;
}

/// Bottom sheet'ni shisha fonda ochish ([showModalBottomSheet] o'rniga).
///
/// Sheet'ning o'z foni shaffof qilinadi, kontent [GlassSurface.sheet] ichida
/// chiziladi — ostidagi sahifa xira ko'rinib turadi.
Future<T?> showGlassSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool useSafeArea = true,
  bool useRootNavigator = false,
  bool isDismissible = true,
  bool enableDrag = true,
  bool? showDragHandle,
  BoxConstraints? constraints,
  Color? barrierColor,
}) {
  final radius = context.radius.sheet;
  final sheetTheme = Theme.of(context).bottomSheetTheme;
  // Tortish chizig'i shisha ICHIDA chiziladi (Flutter'niki shaffof fonda
  // shisha ustida osilib qolardi).
  final handle = showDragHandle ?? sheetTheme.showDragHandle ?? false;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    useRootNavigator: useRootNavigator,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    showDragHandle: false,
    constraints: constraints,
    barrierColor: barrierColor,
    backgroundColor: AppColors.transparent,
    elevation: 0,
    clipBehavior: Clip.none,
    // Klaviatura ochilsa butun oyna klaviatura ustiga ko'tariladi ([KeyboardLift]).
    builder: (sheetContext) => KeyboardLift(
      child: GlassSurface.sheet(
      borderRadius: BorderRadius.only(topLeft: radius.topLeft, topRight: radius.topRight),
      child: !handle
          ? Builder(builder: builder)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 5,
                    margin: const EdgeInsets.only(top: 10, bottom: 6),
                    decoration: BoxDecoration(
                      color: sheetTheme.dragHandleColor ?? context.color.border,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                Flexible(child: Builder(builder: builder)),
              ],
            ),
      ),
    ),
  );
}

/// Native ko'rinishni (Yandex xarita) o'rab turadi: ekranda turgan paytda
/// [GlassSurface.nativeViews] ni oshiradi — ustidan ochilgan sheetlar
/// shaffof emas, to'liq rangli chiziladi (xarita va qora dog' ko'rinmaydi).
class NativeViewMark extends StatefulWidget {
  final Widget child;

  const NativeViewMark({super.key, required this.child});

  @override
  State<NativeViewMark> createState() => _NativeViewMarkState();
}

class _NativeViewMarkState extends State<NativeViewMark> {
  @override
  void initState() {
    super.initState();
    GlassSurface.nativeViews.value++;
  }

  @override
  void dispose() {
    GlassSurface.nativeViews.value--;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
