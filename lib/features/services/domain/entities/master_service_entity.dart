import '../../../../src.dart';

/// Narx birligi (dizayn E4.2 "Narx birligi": Dona · m² · Soat).
enum PriceUnit { piece, squareMeter, hour }

/// Ustaning xizmati (dizayn E4.1, E4.6).
class MasterServiceEntity extends Equatable {
  final String id;
  final String title;
  final ServiceKind kind;
  final int price;
  final PriceUnit unit;

  /// Taxminiy davomiylik, daqiqa. `null` — "kelishiladi".
  final int? durationMinutes;
  final String description;

  /// Mijozlarga ko'rinadimi.
  final bool active;

  /// Namuna rasmlari soni (statik rejimda — namunaviy rasmlar ko'rsatiladi).
  final int photos;

  /// Serverdagi rasm (`image`, to'liq URL).
  final String? imageUrl;

  /// Yangi tanlangan rasm fayli (saqlashda multipart `image` bo'lib ketadi).
  final String? localImagePath;

  /// Kafolat muddati, oy (`null` — kafolatsiz).
  final int? warrantyMonths;

  /// Xizmat qo'shilgan sana.
  final DateTime? createdAt;

  /// Statistika (dizayn E4.6 `Stats`): ko'rishlar, buyurtmalar, reyting.
  final int views;
  final int ordersCount;
  final double rating;

  const MasterServiceEntity({
    required this.id,
    required this.title,
    required this.kind,
    required this.price,
    this.unit = PriceUnit.piece,
    this.durationMinutes,
    this.description = '',
    this.active = true,
    this.photos = 0,
    this.imageUrl,
    this.localImagePath,
    this.warrantyMonths,
    this.createdAt,
    this.views = 0,
    this.ordersCount = 0,
    this.rating = 0,
  });

  MasterServiceEntity copyWith({
    String? title,
    ServiceKind? kind,
    int? price,
    PriceUnit? unit,
    int? durationMinutes,
    bool clearDuration = false,
    String? description,
    bool? active,
    int? photos,
    String? imageUrl,
  }) {
    return MasterServiceEntity(
      id: id,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      durationMinutes: clearDuration ? null : (durationMinutes ?? this.durationMinutes),
      description: description ?? this.description,
      active: active ?? this.active,
      photos: photos ?? this.photos,
      imageUrl: imageUrl ?? this.imageUrl,
      localImagePath: localImagePath,
      warrantyMonths: warrantyMonths,
      createdAt: createdAt,
      views: views,
      ordersCount: ordersCount,
      rating: rating,
    );
  }

  /// Ko'rsatiladigan rasmlar soni (server rasmi yoki tanlangan fayl — 1 ta).
  int get photoCount =>
      (imageUrl?.isNotEmpty ?? false) || (localImagePath?.isNotEmpty ?? false) ? (photos < 1 ? 1 : photos) : photos;

  @override
  List<Object?> get props => [
        id,
        title,
        kind,
        price,
        unit,
        durationMinutes,
        description,
        active,
        photos,
        imageUrl,
        localImagePath,
        warrantyMonths,
        createdAt,
        views,
        ordersCount,
        rating,
      ];
}
