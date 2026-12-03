
import '../../src.dart';
import '../../src2.dart';

@lazySingleton
class GeolocatorService{

  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  Future<Position> getCurrentPosition() async {
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Joriy joylashuvni olishga urinadi: GPS yoqilgan va ruxsat berilgan
  /// bo'lsa (kerak bo'lsa ruxsat so'raydi) — joylashuv, aks holda `null`.
  /// Hech qachon xato tashlamaydi.
  ///
  /// * Oxirgi ma'lum joylashuv [maxAge] dan yangi bo'lsa — GPS yoqilmaydi.
  /// * Aks holda yangi o'lchov, lekin [timeout] dan keyin GPS **o'chadi**
  ///   (`LocationSettings.timeLimit`). Avval `Future.timeout` ishlatilgan edi:
  ///   u faqat kutishni to'xtatadi, GPS esa (masalan bino ichida) fix topguncha
  ///   ishlab, batareyani yeb, telefonni qizdirardi.
  Future<Position?> tryGetPosition({
    Duration timeout = const Duration(seconds: 8),
    Duration maxAge = const Duration(minutes: 2),
    LocationAccuracy accuracy = LocationAccuracy.high,
  }) async {
    Position? last;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return null;
      }
      last = await Geolocator.getLastKnownPosition();
      if (last != null && DateTime.now().difference(last.timestamp) < maxAge) return last;
      return await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: accuracy, timeLimit: timeout),
      );
    } catch (_) {
      // Vaqt tugadi / xato — eskirgan bo'lsa ham oxirgi ma'lum joylashuv.
      return last;
    }
  }

  Future<Position?> getLastKnownPosition() async {
    return await Geolocator.getLastKnownPosition();
  }

  Future<bool> openLocationSettings() async {
    return await Geolocator.openLocationSettings();
  }

  Future<bool> openAppSettings() async {
    return await Geolocator.openAppSettings();
  }

  Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    );
  }

  Future<double> distanceBetween({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) async {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  Future<double> bearingBetween({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) async {
    return Geolocator.bearingBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }
}