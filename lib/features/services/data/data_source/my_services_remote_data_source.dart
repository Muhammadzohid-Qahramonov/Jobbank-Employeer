import '../../../../src.dart';

abstract interface class MyServicesRemoteDataSource {
  Future<List<MasterServiceEntity>> getServices();

  /// Yangi xizmat qo'shish yoki mavjudini yangilash.
  Future<MasterServiceEntity> save(MasterServiceEntity service);

  Future<MasterServiceEntity> setActive(String id, bool active);

  /// Xizmatni butunlay o'chirish.
  Future<void> delete(String id);
}

/// Mening xizmatlarim (E4.1–E4.6) — mobil API:
/// `GET /provider/services?status=all`, `POST /provider/services`,
/// `PUT /provider/services/{id}` (rasm bilan — `POST` + `_method=PUT`),
/// `DELETE /provider/services/{id}`.
///
/// API'da xizmat nomi va tavsifi uch tilda majburiy (`title_uz/ru/en`,
/// `description_uz/ru/en`) — usta bitta matn kiritadi, u uchala tilga
/// yoziladi. Taxminiy davomiylik, ko'rishlar va kafolat uchun maydon yo'q —
/// davomiylik sessiya davomida lokal saqlanadi.
@LazySingleton(as: MyServicesRemoteDataSource)
class MyServicesRemoteDataSourceImpl implements MyServicesRemoteDataSource {
  final Dio _dio;
  final CatalogResolver _catalog;

  MyServicesRemoteDataSourceImpl(this._dio, this._catalog);

  /// API rejimida oxirgi yuklangan ro'yxat va lokal davomiyliklar.
  List<MasterServiceEntity> _cache = [];
  final Map<String, int?> _durations = {};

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

  MasterServiceEntity _fromJson(Map<String, dynamic> json) {
    final id = jsonString(json['id']);
    final image = jsonStringOrNull(json['image']);
    return MasterServiceEntity(
      id: id,
      title: _localized(json, 'title'),
      kind: CatalogResolver.kindOf(json['category']),
      price: jsonDouble(json['price']).round(),
      unit: _unit(jsonStringOrNull(json['type_price'])),
      durationMinutes: _durations[id],
      description: _localized(json, 'description'),
      active: jsonBool(json['is_active'], true),
      imageUrl: image == null ? null : ApiConst.imageUrl(image),
      createdAt: jsonDate(json['created_at'])?.toLocal(),
      views: jsonInt(json['views']),
      ordersCount: jsonInt(json['orders_count']),
      rating: jsonDouble(json['rating'] ?? json['average_rating']),
    );
  }

  /// `POST|PUT` tanasi (rasm bo'lsa — multipart).
  Future<Object> _body(MasterServiceEntity service, {bool update = false}) async {
    final categoryId = await _catalog.categoryIdOf(service.kind);
    if (categoryId == null) {
      throw const ServerException("Kategoriya topilmadi. Internetni tekshirib, qayta urinib ko'ring.");
    }
    final title = service.title.trim();
    final description = service.description.trim().isEmpty ? title : service.description.trim();
    final fields = <String, dynamic>{
      'category_id': categoryId,
      'title_uz': title,
      'title_ru': title,
      'title_en': title,
      'description_uz': description,
      'description_ru': description,
      'description_en': description,
      'price': service.price,
      'type_price': _typePrice(service.unit),
      'is_active': service.active ? 1 : 0,
    };
    final path = service.localImagePath;
    if (path == null || path.isEmpty) return fields;
    return FormData.fromMap({
      ...fields,
      if (update) '_method': 'PUT',
      'image': await MultipartFile.fromFile(path, filename: path.split(Platform.pathSeparator).last),
    });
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
      _cache = [for (final json in ApiEnvelope.list(response.data, 'services')) _fromJson(json)];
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
      final body = await _body(service, update: !isNew);
      final Response<dynamic> response;
      if (isNew) {
        response = await _dio.post(ApiConst.services, data: body);
      } else if (body is FormData) {
        // Multipart'da PUT ishlamaydi — `POST` + `_method=PUT`.
        response = await _dio.post(ApiConst.service(int.parse(service.id)), data: body);
      } else {
        response = await _dio.put(ApiConst.service(int.parse(service.id)), data: body);
      }
      final data = ApiEnvelope.dataMap(response.data);
      final json = jsonMap(data['service']);
      final id = jsonStringOrNull(json['id']) ?? service.id;
      _durations[id] = service.durationMinutes;
      final image = jsonStringOrNull(json['image']);
      final saved = MasterServiceEntity(
        id: id,
        title: service.title,
        kind: service.kind,
        price: service.price,
        unit: service.unit,
        durationMinutes: service.durationMinutes,
        description: service.description,
        active: service.active,
        imageUrl: image == null ? service.imageUrl : ApiConst.imageUrl(image),
        createdAt: service.createdAt ?? DateTime.now(),
        views: service.views,
        ordersCount: service.ordersCount,
        rating: service.rating,
      );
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
    // PUT barcha asosiy maydonlarni talab qiladi — joriy qiymatlar bilan yuboramiz.
    return save(_cache[index].copyWith(active: active));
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
}
