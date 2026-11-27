import '../../../../src.dart';

/// Geografik nuqta (kenglik, uzunlik).
class GeoPoint extends Equatable {
  final double latitude;
  final double longitude;

  const GeoPoint(this.latitude, this.longitude);

  /// Toshkent markazi — joylashuv noma'lum bo'lganda.
  static const GeoPoint tashkent = GeoPoint(41.311081, 69.240562);

  @override
  List<Object?> get props => [latitude, longitude];
}
