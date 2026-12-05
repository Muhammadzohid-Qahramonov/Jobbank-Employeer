import '../../../../src.dart';

/// Buyurtma holati (dizayn E3.3 "Buyurtma holati"):
/// Yangi so'rov → Qabul qilindi → Ish boshlandi → Tugallandi.
enum OrderStatus {
  /// Ustaga kelgan yangi so'rov — hali qabul qilinmagan.
  newRequest,

  /// Usta qabul qildi — buyurtma unga biriktirildi.
  assigned,

  /// Usta ishni boshladi (taymer ishlayapti).
  started,

  /// Ish yakunlandi.
  completed,

  /// Rad etilgan yoki mijoz bekor qilgan.
  cancelled;

  bool get isActive => this == assigned || this == started;

  /// Bosqich raqami (0 — Qabul qilindi, 1 — Ish boshlandi, 2 — Tugallandi).
  int get step => switch (this) {
        newRequest => -1,
        assigned => 0,
        started => 1,
        completed => 2,
        cancelled => -1,
      };
}

/// Ustaning buyurtmasi.
class OrderEntity extends Equatable {
  /// Buyurtma raqami, masalan `JB-2481`.
  final String number;
  final OrderStatus status;

  /// Tezkor buyurtma (1 daqiqa ichida javob berish kerak).
  final bool isQuick;
  final ServiceKind kind;
  final String serviceTitle;

  /// Miqdor ("3 ta"). 1 bo'lsa ko'rsatilmaydi.
  final int quantity;

  /// Xizmat narxi (mijoz tanlagan).
  final int price;

  /// Mijozdan olinadigan yakuniy summa (ish yakunida tahrirlanadi).
  final int? finalPrice;

  /// Yakuniy summa izohi ("Gofra quvur — 45 000 so'm").
  final String? priceNote;
  final String clientName;

  /// Yashirilgan raqam: "+998 90 *** ** 21".
  final String clientPhone;

  /// Mijozning profil rasmi (bo'lmasa — bosh harflar).
  final String? clientAvatar;

  /// Qisqa manzil (kartada).
  final String address;

  /// To'liq manzil (tafsilotda).
  final String fullAddress;

  /// Manzil koordinatasi (xaritada belgi va marshrut uchun).
  final GeoPoint? location;

  /// Ustagacha masofa, km.
  final double? distanceKm;

  /// Yetib borish vaqti, daqiqa.
  final int? etaMinutes;

  /// Mijoz izohi.
  final String comment;

  /// Mijoz biriktirgan rasmlar soni.
  final int clientPhotos;

  /// Buyurtma berilgan vaqt.
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;

  /// Mijoz belgilagan bajarish vaqti ("Bugun, 16:00"); `null` — hozir.
  final DateTime? scheduledAt;

  /// Tezkor so'rovga javob berish uchun qolgan soniyalar (yuklangan paytdagi).
  final int? secondsLeft;

  /// Tezkor so'rovga javob berish muddati (qurilma soati bo'yicha:
  /// yuklangan payt + `seconds_left`). Ekranda [remainingSeconds] ishlatiladi.
  final DateTime? expiresAt;

  /// Mijoz bahosi (1..5) va sharhi.
  final int? rating;
  final String? review;

  /// Usta yozgan ish izohi (yakunlashda).
  final String? workComment;

  const OrderEntity({
    required this.number,
    required this.status,
    required this.kind,
    required this.serviceTitle,
    required this.price,
    required this.clientName,
    required this.createdAt,
    this.isQuick = false,
    this.quantity = 1,
    this.finalPrice,
    this.priceNote,
    this.clientPhone = '',
    this.clientAvatar,
    this.address = '',
    this.fullAddress = '',
    this.location,
    this.distanceKm,
    this.etaMinutes,
    this.comment = '',
    this.clientPhotos = 0,
    this.startedAt,
    this.finishedAt,
    this.scheduledAt,
    this.secondsLeft,
    this.expiresAt,
    this.rating,
    this.review,
    this.workComment,
  });

  /// Javob berish uchun HOZIR qolgan soniyalar: sahifa qachon ochilmasin
  /// (karta, so'rov sahifasi, push'dan) — bitta muddat bo'yicha to'g'ri qiymat.
  int? get remainingSeconds {
    final at = expiresAt;
    if (at == null) return secondsLeft;
    final left = at.difference(DateTime.now()).inSeconds;
    return left < 0 ? 0 : left;
  }

  /// Mijozdan olinadigan summa (tahrirlanmagan bo'lsa — xizmat narxi).
  int get total => finalPrice ?? price;

  /// Qo'shimcha ish va material summasi.
  int get extra => total - price;

  /// "Dilnoza R." — qisqa ism.
  String get clientShortName {
    final parts = clientName.trim().split(RegExp(r'\s+'));
    if (parts.length < 2 || parts[1].isEmpty) return clientName;
    return '${parts.first} ${parts[1][0]}.';
  }

  /// Ish davomiyligi (boshlangan bo'lsa).
  Duration? get workDuration {
    final start = startedAt;
    if (start == null) return null;
    return (finishedAt ?? DateTime.now()).difference(start);
  }

  OrderEntity copyWith({
    OrderStatus? status,
    int? finalPrice,
    String? priceNote,
    DateTime? startedAt,
    DateTime? finishedAt,
    String? workComment,
  }) {
    return OrderEntity(
      number: number,
      status: status ?? this.status,
      isQuick: isQuick,
      kind: kind,
      serviceTitle: serviceTitle,
      quantity: quantity,
      price: price,
      finalPrice: finalPrice ?? this.finalPrice,
      priceNote: priceNote ?? this.priceNote,
      clientName: clientName,
      clientPhone: clientPhone,
      clientAvatar: clientAvatar,
      address: address,
      fullAddress: fullAddress,
      location: location,
      distanceKm: distanceKm,
      etaMinutes: etaMinutes,
      comment: comment,
      clientPhotos: clientPhotos,
      createdAt: createdAt,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      scheduledAt: scheduledAt,
      secondsLeft: secondsLeft,
      expiresAt: expiresAt,
      rating: rating,
      review: review,
      workComment: workComment ?? this.workComment,
    );
  }

  @override
  List<Object?> get props => [
        number,
        status,
        isQuick,
        kind,
        serviceTitle,
        quantity,
        price,
        finalPrice,
        priceNote,
        clientName,
        clientPhone,
        clientAvatar,
        address,
        fullAddress,
        location,
        distanceKm,
        etaMinutes,
        comment,
        clientPhotos,
        scheduledAt,
        createdAt,
        startedAt,
        finishedAt,
        // `secondsLeft` / `expiresAt` taqqoslanmaydi: har yangilanishda bir
        // necha millisoniyaga farq qiladi — ro'yxat behuda "o'zgarmasin",
        // muddat esa birinchi yuklangandagisicha qoladi.
        rating,
        review,
        workComment,
      ];
}
