import '../../src.dart';

/// Ilovadagi lokal ma'lumotlarni (yo'nalishlar [ServiceKind], Toshkent
/// tumanlari [Districts]) mobil API ID lariga moslaydi:
///
/// * `GET /public/categories` — kategoriya ID ↔ [ServiceKind];
/// * `GET /public/regions/regions`, `/public/regions/by-parent` — viloyat va
///   tuman ID lari.
///
/// Natijalar sessiya davomida keshlanadi. Topilmasa `null` qaytadi.
@lazySingleton
class CatalogResolver {
  final Dio _dio;

  CatalogResolver(this._dio);

  List<Map<String, dynamic>>? _categories;
  int? _tashkentId;
  List<Map<String, dynamic>>? _districts;

  // ==================== KATEGORIYALAR ====================

  /// Kategoriya sarlavhasi / slug'idan yo'nalishni aniqlaydi.
  static ServiceKind kindOf(dynamic category) {
    final map = jsonMap(category);
    final text = [
      map['slug'],
      map['title_uz'],
      map['title'],
      map['title_ru'],
      map['title_en'],
    ].where((v) => v != null).join(' ').toLowerCase();
    if (text.contains('santex') || text.contains('сантех') || text.contains('plumb')) return ServiceKind.plumbing;
    if (text.contains('elektr') || text.contains('электр') || text.contains('electr')) return ServiceKind.electrical;
    if (text.contains('maishiy') || text.contains('texnika') || text.contains('техник') || text.contains('applian')) {
      return ServiceKind.appliances;
    }
    if (text.contains('dezinf') || text.contains('дезинф') || text.contains('disinf')) return ServiceKind.disinfection;
    if (text.contains('tozala') || text.contains('убор') || text.contains('clean')) return ServiceKind.cleaning;
    return ServiceKind.repair;
  }

  Future<List<Map<String, dynamic>>> categories() async {
    final cached = _categories;
    if (cached != null) return cached;
    final response = await _dio.get(ApiConst.publicCategories);
    final data = ApiEnvelope.data(response.data);
    final raw = data is List ? data : jsonList(jsonMap(data)['categories']);
    return _categories = [for (final c in raw) jsonMap(c)];
  }

  /// Yo'nalish uchun backend kategoriya ID si (birinchi mos kelgani).
  Future<int?> categoryIdOf(ServiceKind kind) async {
    try {
      for (final c in await categories()) {
        if (kindOf(c) == kind) return jsonIntOrNull(c['id']);
      }
    } catch (_) {}
    return null;
  }

  // ==================== HUDUDLAR ====================

  /// Toshkent shahri ID si.
  Future<int?> tashkentId() async {
    final cached = _tashkentId;
    if (cached != null) return cached;
    try {
      final response = await _dio.get(ApiConst.publicRegions);
      final regions = ApiEnvelope.list(response.data);
      Map<String, dynamic>? city;
      for (final r in regions) {
        final name = jsonString(r['name_uz'] ?? r['name']).toLowerCase();
        if (name.contains('toshkent') && (name.contains('shahri') || name.contains('shahar'))) {
          city = r;
          break;
        }
        if (city == null && name.contains('toshkent')) city = r;
      }
      return _tashkentId = city == null ? null : jsonIntOrNull(city['id']);
    } catch (_) {
      return null;
    }
  }

  /// Tuman slug'i ([Districts]) uchun backend ID si.
  Future<int?> districtIdOf(String slug) async {
    final regionId = await tashkentId();
    if (regionId == null) return null;
    try {
      final items = _districts ??= ApiEnvelope.list(
        (await _dio.get(ApiConst.publicRegionsByParent, queryParameters: {'parent_id': regionId})).data,
      );
      final local = Districts.all.where((d) => d.slug == slug);
      if (local.isEmpty) return null;
      final wanted = _norm(local.first.uz);
      for (final item in items) {
        final name = _norm(jsonString(item['name_uz'] ?? item['name']));
        if (name.isNotEmpty && (name.startsWith(wanted) || wanted.startsWith(name))) {
          return jsonIntOrNull(item['id']);
        }
      }
    } catch (_) {}
    return null;
  }

  /// Backend tuman nomidan lokal slug ("Chilonzor tumani" → `chilonzor`).
  static String? districtSlugOf(dynamic district) {
    final wanted = _norm(jsonString(jsonMap(district)['name_uz'] ?? jsonMap(district)['name']));
    if (wanted.isEmpty) return null;
    for (final d in Districts.all) {
      final name = _norm(d.uz);
      if (name.startsWith(wanted) || wanted.startsWith(name)) return d.slug;
    }
    return null;
  }

  /// "Mirzo Ulug'bek tumani" → "mirzoulugbek".
  static String _norm(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r"tumani|tuman|район|district"), '')
      .replaceAll(RegExp(r"[^a-z0-9а-я]"), '');
}
