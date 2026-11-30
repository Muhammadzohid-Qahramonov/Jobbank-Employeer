import '../../../../src.dart';

abstract interface class MyServicesRemoteDataSource {
  Future<List<MasterServiceEntity>> getServices();

  /// Yangi xizmat qo'shish yoki mavjudini yangilash.
  Future<MasterServiceEntity> save(MasterServiceEntity service);

  Future<MasterServiceEntity> setActive(String id, bool active);

  /// Xizmatni butunlay o'chirish.
  Future<void> delete(String id);

  /// Xizmat bo'yicha so'nggi sharhlar.
  Future<List<ReviewEntity>> getReviews(String id, {int limit = 2});
}

/// Mening xizmatlarim (E4.1–E4.6) — mobil API:
/// * `GET /provider/services?status=all`, `GET /provider/services/{id}`;
/// * `POST /provider/services`, `PUT /provider/services/{id}` (faqat
///   `title_uz`, `description_uz` majburiy; `duration_minutes`, `warranty_months`);
/// * rasmlar: `POST /provider/services/{id}/images` (multipart `images[]`,
///   jami ≤ 6), `DELETE /provider/services/{id}/images/{image_id}`;
/// * `DELETE /provider/services/{id}`;
/// * sharhlar: `GET /provider/services/{id}/reviews`.
@LazySingleton(as: MyServicesRemoteDataSource)
class MyServicesRemoteDataSourceImpl implements MyServicesRemoteDataSource {
  final Dio _dio;
  final CatalogResolver _catalog;

  MyServicesRemoteDataSourceImpl(this._dio, this._catalog);

  /// API rejimida oxirgi yuklangan ro'yxat.
  List<MasterServiceEntity> _cache = [];

  final List<MasterServiceEntity> _static = [
    MasterServiceEntity(
      id: 's1',
      title: 'Kran almashtirish',
      kind: ServiceKind.plumbing,
      price: 150000,
      durationMinutes: 60,
      description: "Eski kranni yechib, yangisini o'rnataman. Material mijozdan yoki kelishilgan "
          "holda olib kelaman. Ishdan keyin joyni tozalab ketaman.",
      photos: 3,
      warrantyMonths: 3,
      createdAt: DateTime(2026, 10, 12),
      views: 248,
      ordersCount: 32,
      rating: 4.9,
    ),
    MasterServiceEntity(
      id: 's2',
      title: "Unitaz o'rnatish",
      kind: ServiceKind.plumbing,
      price: 100000,
      durationMinutes: 90,
      photos: 2,
      warrantyMonths: 6,
      createdAt: DateTime(2026, 9, 28),
      views: 176,
      ordersCount: 21,
      rating: 4.8,
    ),
    MasterServiceEntity(
      id: 's3',
      title: 'Kanalizatsiyani tozalash',
      kind: ServiceKind.plumbing,
      price: 25000,
      unit: PriceUnit.squareMeter,
      durationMinutes: 120,
      photos: 1,
      createdAt: DateTime(2026, 9, 15),
      views: 94,
      ordersCount: 12,
      rating: 4.7,
    ),
    MasterServiceEntity(
      id: 's4',
      title: "Santexnika ta'miri",
      kind: ServiceKind.plumbing,
      price: 80000,
      unit: PriceUnit.hour,
      photos: 2,
      createdAt: DateTime(2026, 8, 30),
      views: 131,
      ordersCount: 18,
      rating: 4.9,
    ),
    MasterServiceEntity(
      id: 's5',
      title: "Suv isitgich o'rnatish",
      kind: ServiceKind.plumbing,
      price: 300000,
      durationMinutes: 120,
      active: false,
      photos: 1,
      warrantyMonths: 12,
      createdAt: DateTime(2026, 8, 2),
      views: 57,
      ordersCount: 4,
      rating: 5.0,
    ),
  ];

  List<MasterServiceEntity> get _services => StaticMode.enabled ? _static : _cache;

  // ==================== API MAPPER ====================

  static PriceUnit _unit(String? type) => switch (type) {
        'm2' => PriceUnit.squareMeter,
        'soat' => PriceUnit.hour,
        _ => PriceUnit.piece,
      };

  static String _typePrice(PriceUnit unit) => switch (unit) {
        PriceUnit.squareMeter => 'm2',
        PriceUnit.hour => 'soat',
        PriceUnit.piece => 'dona',
      };

  /// Joriy til bo'yicha `title_uz | title_ru | title_en`.
  static String _localized(Map<String, dynamic> json, String key) {
    final lang = AppLocale.current == AppLocale.uzCyrl ? AppLocale.uz : AppLocale.current;
    return jsonStringOrNull(json['${key}_$lang']) ?? jsonString(json['${key}_uz'] ?? json[key]);
  }

  static MasterServiceEntity _fromJson(Map<String, dynamic> json) {
    final images = <ServiceImageEntity>[
      for (final item in jsonList(json['images']))
        if (jsonStringOrNull(jsonMap(item)['url']) case final url?)
          ServiceImageEntity(jsonInt(jsonMap(item)['id']), ApiConst.imageUrl(url)),
    ];
    final image = jsonStringOrNull(json['image']);
    if (images.isEmpty && image != null) images.add(ServiceImageEntity(0, ApiConst.imageUrl(image)));
    return MasterServiceEntity(
      id: jsonString(json['id']),
      title: _localized(json, 'title'),
      kind: CatalogResolver.kindOf(json['category']),
      price: jsonDouble(json['price']).round(),
      unit: _unit(jsonStringOrNull(json['type_price'])),
      durationMinutes: jsonIntOrNull(json['duration_minutes']),
      description: _localized(json, 'description'),
      active: jsonBool(json['is_active'], true),
      images: images,
      warrantyMonths: jsonIntOrNull(json['warranty_months']),
      createdAt: jsonDate(json['created_at'])?.toLocal(),
      views: jsonInt(json['views_count']),
      ordersCount: jsonInt(json['orders_count']),
      rating: jsonDouble(json['average_rating']),
      reviewsCount: jsonInt(json['reviews_count']),
    );
  }

  /// `POST|PUT` tanasi (JSON). Rasmlar alohida endpoint orqali yuklanadi.
  Future<Map<String, dynamic>> _body(MasterServiceEntity service) async {
    final categoryId = await _catalog.categoryIdOf(service.kind);
    if (categoryId == null) {
      throw const ServerException("Kategoriya topilmadi. Internetni tekshirib, qayta urinib ko'ring.");
    }
    final title = service.title.trim();
    final description = service.description.trim().isEmpty ? title : service.description.trim();
    return {
      'category_id': categoryId,
      'title_uz': title,
      'description_uz': description,
      'price': service.price,
      'type_price': _typePrice(service.unit),
      'is_active': service.active ? 1 : 0,
      if (service.durationMinutes != null) 'duration_minutes': service.durationMinutes,
      if (service.warrantyMonths != null) 'warranty_months': service.warrantyMonths,
    };
  }

  /// Rasmlarni sinxronlash: o'chirilganlar (asosiy `id = 0` — oxirida) va
  /// yangi fayllar.
  Future<void> _syncImages(int id, MasterServiceEntity service) async {
    final removed = [...service.removedImageIds]..sort((a, b) => b.compareTo(a));
    for (final imageId in removed) {
      await _dio.delete(ApiConst.serviceImage(id, imageId));
    }
    if (service.localImages.isEmpty) return;
    final form = FormData();
    for (final path in service.localImages) {
      form.files.add(MapEntry(
        'images[]',
        await MultipartFile.fromFile(path, filename: path.split(Platform.pathSeparator).last),
      ));
    }
    final response = await _dio.post(ApiConst.serviceImages(id), data: form);
    ApiEnvelope.ensure(response.data);
  }

  /// `GET /provider/services/{id}` — to'liq ma'lumot (rasmlar, tavsif...).
  Future<MasterServiceEntity> _fetch(int id) async {
    final response = await _dio.get(ApiConst.service(id));
    final data = ApiEnvelope.dataMap(response.data);
    return _fromJson(jsonMap(data['service'] ?? data));
  }

  void _store(MasterServiceEntity service) {
    final index = _cache.indexWhere((s) => s.id == service.id);
    if (index < 0) {
      _cache.insert(0, service);
    } else {
      _cache[index] = service;
    }
  }

  // ==================== METODLAR ====================

  @override
  Future<List<MasterServiceEntity>> getServices() async {
    if (StaticMode.enabled) {
      await StaticMode.delay(400);
      return List.unmodifiable(_static);
    }
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.services, queryParameters: {'status': 'all', 'per_page': 50, 'page': 1});
      _cache = [for (final json in ApiEnvelope.list(response.data, 'items')) _fromJson(json)];
      return List.unmodifiable(_cache);
    });
  }

  @override
  Future<MasterServiceEntity> save(MasterServiceEntity service) async {
    if (StaticMode.enabled) {
      await StaticMode.delay();
      final index = _static.indexWhere((s) => s.id == service.id);
      if (index < 0) {
        _static.insert(0, service);
      } else {
        _static[index] = service;
      }
      return service;
    }
    final isNew = int.tryParse(service.id) == null;
    return dioGuard(() async {
      final body = await _body(service);
      final Response<dynamic> response = isNew
          ? await _dio.post(ApiConst.services, data: body)
          : await _dio.put(ApiConst.service(int.parse(service.id)), data: body);
      final data = ApiEnvelope.dataMap(response.data);
      final id = jsonIntOrNull(jsonMap(data['service'])['id']) ?? int.parse(service.id);
      await _syncImages(id, service);
      MasterServiceEntity saved;
      try {
        saved = await _fetch(id);
      } catch (_) {
        saved = service.copyWith(localImages: const [], removedImageIds: const []);
      }
      _store(saved);
      return saved;
    });
  }

  @override
  Future<MasterServiceEntity> setActive(String id, bool active) async {
    final index = _services.indexWhere((s) => s.id == id);
    if (index < 0) throw const ServerException('Xizmat topilmadi', statusCode: 404);
    if (StaticMode.enabled) {
      await StaticMode.delay(200);
      return _static[index] = _static[index].copyWith(active: active);
    }
    // PUT barcha asosiy maydonlarni talab qiladi, ro'yxatda esa tavsif yo'q —
    // avval to'liq xizmatni olamiz.
    final full = await dioGuard(() => _fetch(int.parse(id)));
    return save(full.copyWith(active: active, localImages: const [], removedImageIds: const []));
  }

  @override
  Future<void> delete(String id) async {
    if (StaticMode.enabled) {
      await StaticMode.delay(300);
      _static.removeWhere((s) => s.id == id);
      return;
    }
    await dioGuard(() async {
      final response = await _dio.delete(ApiConst.service(int.parse(id)));
      ApiEnvelope.ensure(response.data);
      _cache.removeWhere((s) => s.id == id);
    });
  }

  @override
  Future<List<ReviewEntity>> getReviews(String id, {int limit = 2}) async {
    if (StaticMode.enabled) return const [];
    final serviceId = int.tryParse(id);
    if (serviceId == null) return const [];
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.serviceReviews(serviceId),
        queryParameters: {'per_page': limit, 'page': 1},
      );
      return [for (final json in ApiEnvelope.list(response.data, 'items')) ReviewsRemoteDataSourceImpl.fromJson(json)];
    });
  }
}
