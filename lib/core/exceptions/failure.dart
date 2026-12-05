import 'app_exception.dart';

/// Domain qatlami xatoliklari. UseCase'lar `Either<Failure, T>` qaytaradi.
sealed class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  final int? statusCode;

  /// Server xato kodi (`provider_busy`, …) va `data`.
  final String? code;
  final Map<String, dynamic> data;

  const ServerFailure(super.message, {this.statusCode, this.code, this.data = const {}});
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = "Internet bilan aloqa yo'q"]);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = "Mahalliy xotira xatosi"]);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = "Noma'lum xatolik yuz berdi"]);
}

/// Joylashuv xatoligi — UI [reason] bo'yicha tarjima qilingan matn ko'rsatadi.
class LocationFailure extends Failure {
  final LocationErrorReason reason;

  const LocationFailure(this.reason, [super.message = 'Location error']);
}

extension FailureCodes on Failure {
  /// Tezkor taklif endi mavjud emas: muddati (60 + 3 s) o'tgan yoki usta uni
  /// rad etgan (`410 offer_expired | offer_declined`).
  bool get isOfferGone {
    final f = this;
    return f is ServerFailure &&
        (f.statusCode == 410 || f.code == 'offer_expired' || f.code == 'offer_declined');
  }
}
