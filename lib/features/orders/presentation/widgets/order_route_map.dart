import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:yandex_mapkit/yandex_mapkit.dart' as ym;

import '../../../../src.dart';

/// Marshrut ma'lumoti (Yandex hisoblagan masofa va vaqt, MapKit tilida —
/// masalan "2,4 km", "8 daq").
class RouteInfo {
  final String distance;
  final String duration;

  const RouteInfo({required this.distance, required this.duration});
}

/// Buyurtma manzili Yandex xaritasida: manzil belgisi, ustaning joylashuvi va
/// ular orasidagi avtomobil marshruti (Yandex Driving).
///
/// Usta joylashuvi — GPS (ruxsat bo'lsa), aks holda
/// [OrdersStaticData.masterLocation].
class OrderRouteMap extends StatefulWidget {
  final GeoPoint destination;
  final double height;
  final double radius;

  /// `false` — xaritani surish/kattalashtirish o'chiq (ro'yxat ichidagi
  /// kichik karta uchun). Bosilganda [onTap] chaqiriladi.
  final bool interactive;

  /// Usta va manzil orasidagi marshrutni chizish.
  final bool showRoute;
  final VoidCallback? onTap;

  /// Marshrut hisoblanganda (masofa va vaqt).
  final ValueChanged<RouteInfo>? onRoute;

  /// Kamerani belgilarga moslashtirishda chetdan qoldiriladigan joy
  /// (masalan pastdan sheet yopib turgan qism uchun), 0..1 ulushda.
  final double bottomInsetFraction;

  const OrderRouteMap({
    super.key,
    required this.destination,
    this.height = 130,
    this.radius = 12,
    this.interactive = false,
    this.showRoute = true,
    this.onTap,
    this.onRoute,
    this.bottomInsetFraction = 0,
  });

  @override
  State<OrderRouteMap> createState() => _OrderRouteMapState();
}

class _OrderRouteMapState extends State<OrderRouteMap> {
  ym.YandexMapController? _controller;
  ym.DrivingSession? _session;
  GeoPoint? _origin;
  ym.Polyline? _route;
  Uint8List? _destinationIcon;
  Uint8List? _originIcon;

  @override
  void initState() {
    super.initState();
    if (widget.showRoute) _loadRoute();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadIcons();
  }

  @override
  void dispose() {
    _session?.close();
    super.dispose();
  }

  Future<void> _loadIcons() async {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final primary = context.color.primary;
    final destination = await _MapMarkers.pin(color: primary, size: 34, dpr: dpr);
    final origin = await _MapMarkers.dot(color: primary, size: 18, dpr: dpr);
    if (!mounted) return;
    setState(() {
      _destinationIcon = destination;
      _originIcon = origin;
    });
  }

  /// Ikki nuqta orasidagi masofa, km (haversine).
  static double _distanceKm(GeoPoint a, GeoPoint b) {
    const r = 6371.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(b.latitude - a.latitude);
    final dLng = rad(b.longitude - a.longitude);
    final h = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(a.latitude)) * math.cos(rad(b.latitude)) * math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.sqrt(h));
  }

  /// Usta manzildan shuncha km dan uzoq bo'lsa (masalan emulyatorning
  /// standart joylashuvi yoki noto'g'ri GPS) — marshrut chizilmaydi, kamera
  /// faqat manzilga yaqinlashadi. Aks holda xarita butun sayyorani ko'rsatadi.
  static const double _maxRouteKm = 80;

  Future<void> _loadRoute() async {
    final position = await sl<GeolocatorService>().tryGetPosition();
    final origin = position == null
        ? (StaticMode.enabled ? OrdersStaticData.masterLocation : null)
        : GeoPoint(position.latitude, position.longitude);
    if (!mounted || origin == null || _distanceKm(origin, widget.destination) > _maxRouteKm) return;
    setState(() => _origin = origin);
    _fitCamera();

    try {
      final (session, result) = await ym.YandexDriving.requestRoutes(
        points: [
          ym.RequestPoint(point: _point(origin), requestPointType: ym.RequestPointType.wayPoint),
          ym.RequestPoint(
            point: _point(widget.destination),
            requestPointType: ym.RequestPointType.wayPoint,
          ),
        ],
        drivingOptions: const ym.DrivingOptions(routesCount: 1),
      );
      _session = session;
      final routes = (await result).routes;
      if (!mounted || routes == null || routes.isEmpty) return;
      final route = routes.first;
      setState(() => _route = route.geometry);
      _fitCamera();
      widget.onRoute?.call(RouteInfo(
        distance: route.metadata.weight.distance.text,
        duration: route.metadata.weight.timeWithTraffic.text,
      ));
    } catch (_) {
      // Marshrut topilmasa — faqat belgilar ko'rsatiladi.
    }
  }

  static ym.Point _point(GeoPoint p) => ym.Point(latitude: p.latitude, longitude: p.longitude);

  void _onMapCreated(ym.YandexMapController controller) {
    _controller = controller;
    _fitCamera(animate: false);
    // Xarita o'lchami hali 0 bo'lsa, birinchi `moveCamera` e'tiborsiz qoladi
    // (dunyo ko'rinishi). Joylashuv tugagach yana bir bor moslaymiz.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitCamera(animate: false);
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _fitCamera(animate: false);
    });
  }

  /// Kamerani manzil, usta va marshrut sig'adigan qilib joylashtiradi.
  Future<void> _fitCamera({bool animate = true}) async {
    final controller = _controller;
    if (controller == null) return;
    final points = <GeoPoint>[
      widget.destination,
      if (_origin != null) _origin!,
      ...?_route?.points.map((p) => GeoPoint(p.latitude, p.longitude)),
    ];
    final animation = animate
        ? const ym.MapAnimation(type: ym.MapAnimationType.smooth, duration: 0.5)
        : null;

    if (points.length < 2) {
      await controller.moveCamera(
        ym.CameraUpdate.newCameraPosition(
          ym.CameraPosition(target: _point(widget.destination), zoom: 15),
        ),
        animation: animation,
      );
      return;
    }

    var north = points.first.latitude, south = north;
    var east = points.first.longitude, west = east;
    for (final p in points) {
      if (p.latitude > north) north = p.latitude;
      if (p.latitude < south) south = p.latitude;
      if (p.longitude > east) east = p.longitude;
      if (p.longitude < west) west = p.longitude;
    }
    // Belgilar chetga yopishib qolmasligi uchun zaxira joy.
    final latPad = (north - south) * 0.25 + 0.002;
    final lngPad = (east - west) * 0.25 + 0.002;
    final bottomPad = (north - south + 2 * latPad) * widget.bottomInsetFraction;
    await controller.moveCamera(
      ym.CameraUpdate.newBounds(
        ym.BoundingBox(
          northEast: ym.Point(latitude: north + latPad, longitude: east + lngPad),
          southWest: ym.Point(latitude: south - latPad - bottomPad, longitude: west - lngPad),
        ),
      ),
      animation: animation,
    );
  }

  List<ym.MapObject> _mapObjects(BuildContext context) {
    final c = context.color;
    final iconScale = Platform.isIOS ? 1 / MediaQuery.devicePixelRatioOf(context) : 1.0;
    final route = _route;
    final origin = _origin;
    return [
      if (route != null)
        ym.PolylineMapObject(
          mapId: const ym.MapObjectId('route'),
          polyline: route,
          strokeColor: c.primary,
          strokeWidth: 4,
          outlineColor: AppColors.cFFFFFF,
          outlineWidth: 1,
        ),
      if (origin != null && _originIcon != null)
        ym.PlacemarkMapObject(
          mapId: const ym.MapObjectId('origin'),
          point: _point(origin),
          opacity: 1,
          zIndex: 1,
          icon: ym.PlacemarkIcon.single(ym.PlacemarkIconStyle(
            image: ym.BitmapDescriptor.fromBytes(_originIcon!),
            scale: iconScale,
          )),
        ),
      if (_destinationIcon != null)
        ym.PlacemarkMapObject(
          mapId: const ym.MapObjectId('destination'),
          point: _point(widget.destination),
          opacity: 1,
          zIndex: 2,
          icon: ym.PlacemarkIcon.single(ym.PlacemarkIconStyle(
            image: ym.BitmapDescriptor.fromBytes(_destinationIcon!),
            scale: iconScale,
          )),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final interactive = widget.interactive;
    // Native xarita ekranda — ustidan ochiladigan sheetlar shaffof emas
    // (Flutter native view'ni xiralashtira olmaydi, qora dog' chiqardi).
    return NativeViewMark(
      child: ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: ym.YandexMap(
          nightModeEnabled: context.isDarkMode,
          mapObjects: _mapObjects(context),
          onMapCreated: _onMapCreated,
          onMapTap: widget.onTap == null ? null : (_) => widget.onTap!(),
          scrollGesturesEnabled: interactive,
          zoomGesturesEnabled: interactive,
          rotateGesturesEnabled: interactive,
          tiltGesturesEnabled: interactive,
          mode2DEnabled: true,
          poiLimit: interactive ? null : 0,
          logoAlignment: const ym.MapAlignment(
            horizontal: ym.HorizontalAlignment.left,
            vertical: ym.VerticalAlignment.bottom,
          ),
        ),
      ),
      ),
    );
  }
}

/// Xarita belgilari — kod bilan chiziladigan PNG'lar (alohida asset kerak emas).
abstract class _MapMarkers {
  static final Map<String, Future<Uint8List>> _cache = {};

  /// Manzil belgisi: oq hoshiyali ko'k doira, markazida oq nuqta.
  static Future<Uint8List> pin({required Color color, required double size, required double dpr}) =>
      _cache.putIfAbsent(
        'pin-${color.toARGB32()}-$size-$dpr',
        () => _draw(color: color, size: size, dpr: dpr, center: true),
      );

  /// Usta joylashuvi: oq hoshiyali kichik ko'k doira.
  static Future<Uint8List> dot({required Color color, required double size, required double dpr}) =>
      _cache.putIfAbsent(
        'dot-${color.toARGB32()}-$size-$dpr',
        () => _draw(color: color, size: size, dpr: dpr, center: false),
      );

  static Future<Uint8List> _draw({
    required Color color,
    required double size,
    required double dpr,
    required bool center,
  }) async {
    final px = (size * dpr).round();
    final shadow = 3 * dpr;
    final total = px + (shadow * 2).round();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final c = Offset(total / 2, total / 2);
    final r = px / 2;

    canvas.drawCircle(
      c.translate(0, dpr),
      r,
      Paint()
        ..color = AppColors.c000000.withValues(alpha: 0.25)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadow),
    );
    canvas.drawCircle(c, r, Paint()..color = AppColors.cFFFFFF);
    canvas.drawCircle(c, r * 0.78, Paint()..color = color);
    if (center) canvas.drawCircle(c, r * 0.3, Paint()..color = AppColors.cFFFFFF);

    final image = await recorder.endRecording().toImage(total, total);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }
}
