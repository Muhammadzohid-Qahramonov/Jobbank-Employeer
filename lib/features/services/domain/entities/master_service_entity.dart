import '../../../../src.dart';

/// Narx birligi (dizayn E4.2 "Narx birligi": Dona · m² · Soat).
enum PriceUnit { piece, squareMeter, hour }

/// Serverdagi xizmat rasmi (`images[] {id, url}`; asosiy rasm `id = 0`).
class ServiceImageEntity extends Equatable {
  final int id;
  final String url;

  const ServiceImageEntity(this.id, this.url);

  @override
  List<Object?> get props => [id, url];
}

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

  /// Namuna rasmlari soni (faqat statik rejimda — namunaviy rasmlar).
  final int photos;

  /// Serverdagi rasmlar (6 tagacha).
  final List<ServiceImageEntity> images;

  /// Yangi tanlangan rasm fayllari — saqlashda yuklanadi.
  final List<String> localImages;

  /// O'chirilishi kerak bo'lgan server rasmlari.
  final List<int> removedImageIds;

  /// Kafolat muddati, oy (`null` — kafolatsiz).
  final int? warrantyMonths;

  /// Xizmat qo'shilgan sana.
  final DateTime? createdAt;

  /// Statistika (dizayn E4.6 `Stats`): ko'rishlar, buyurtmalar, reyting.
  final int views;
  final int ordersCount;
  final double rating;
  final int reviewsCount;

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
    this.images = const [],
    this.localImages = const [],
    this.removedImageIds = const [],
    this.warrantyMonths,
    this.createdAt,
    this.views = 0,
    this.ordersCount = 0,
    this.rating = 0,
    this.reviewsCount = 0,
  });

  /// Ko'rsatiladigan rasmlar soni.
  int get photoCount => images.length + localImages.length > 0 ? images.length + localImages.length : photos;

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
    List<ServiceImageEntity>? images,
    List<String>? localImages,
    List<int>? removedImageIds,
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
      images: images ?? this.images,
      localImages: localImages ?? this.localImages,
      removedImageIds: removedImageIds ?? this.removedImageIds,
      warrantyMonths: warrantyMonths,
      createdAt: createdAt,
      views: views,
      ordersCount: ordersCount,
      rating: rating,
      reviewsCount: reviewsCount,
    );
  }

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
        images,
        localImages,
        removedImageIds,
        warrantyMonths,
        createdAt,
        views,
        ordersCount,
        rating,
        reviewsCount,
      ];
}
