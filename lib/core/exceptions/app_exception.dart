/// Data qatlamida (data_source) tashlanadigan xatoliklar.
/// Repository ularni ushlab, [Failure] ga aylantiradi.
sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);
}

/// Server 2xx dan tashqari javob qaytarganda yoki javobni
/// o'qib bo'lmaganda.
class ServerException extends AppException {
  final int? statusCode;

  /// Server xato kodi (`code`, masalan `provider_busy`, `offer_expired`).
  final String? code;

  /// Xato javobidagi `data` (masalan `active_order`).
  final Map<String, dynamic> data;

  const ServerException(super.message, {this.statusCode, this.code, this.data = const {}});
}

/// Internet/ulanish muammosi (timeout, connection error).
class NetworkException extends AppException {
  const NetworkException([super.message = "Internet bilan aloqa yo'q"]);
}

/// Mahalliy xotira (cache) xatoligi.
class CacheException extends AppException {
  const CacheException([super.message = "Mahalliy xotira xatosi"]);
}

/// Joylashuvni aniqlab bo'lmadi (GPS o'chiq, ruxsat yo'q va h.k.).
enum LocationErrorReason {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unknown,
}

class LocationException extends AppException {
  final LocationErrorReason reason;

  const LocationException(this.reason, [super.message = 'Location error']);
}
