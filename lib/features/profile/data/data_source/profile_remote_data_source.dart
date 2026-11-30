import '../../../../src.dart';

abstract interface class ProfileRemoteDataSource {
  Future<MasterProfileEntity> getProfile();

  Future<MasterProfileEntity> updateProfile(MasterProfileEntity profile);

  /// `POST /provider/profile/avatar` (multipart `avatar`, ≤ 800 KB).
  Future<MasterProfileEntity> uploadAvatar(String path);

  /// `DELETE /provider/profile/avatar`.
  Future<MasterProfileEntity> deleteAvatar();
}

@LazySingleton(as: ProfileRemoteDataSource)
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final Dio _dio;
  final CatalogResolver _catalog;

  ProfileRemoteDataSourceImpl(this._dio, this._catalog);

  /// STATIK: dizayndagi usta (E8.1).
  MasterProfileEntity _profile = StaticMode.enabled ? _staticProfile : MasterProfileEntity.empty;

  static const MasterProfileEntity _staticProfile = MasterProfileEntity(
    fullName: 'Akmal Karimov',
    phone: '+998901234567',
    specialties: [ServiceKind.plumbing, ServiceKind.electrical],
    experience: ExperienceLevel.threeToFive,
    experienceYears: 3,
    about:
        "10 yildan beri santexnika va elektr ishlari bilan shug'ullanaman. Ishga o'z asboblarim bilan boraman.",
    verified: true,
    completedOrders: 312,
    reviewsCount: 128,
    rating: 4.9,
  );

  static ExperienceLevel _level(int years) {
    if (years < 1) return ExperienceLevel.lessThanYear;
    if (years <= 3) return ExperienceLevel.oneToThree;
    if (years <= 5) return ExperienceLevel.threeToFive;
    return ExperienceLevel.custom;
  }

  static int _years(MasterProfileEntity profile) => switch (profile.experience) {
        ExperienceLevel.lessThanYear => 0,
        ExperienceLevel.oneToThree => 2,
        ExperienceLevel.threeToFive => 4,
        ExperienceLevel.custom => profile.experienceYears,
      };

  /// Server rasm qo'yilmaganda `ui-avatars.com` havolasini qaytaradi — bu
  /// holda ilovadagi bosh harfli avatar ko'rsatiladi.
  static String? _avatar(dynamic value) {
    final url = jsonStringOrNull(value);
    if (url == null || url.isEmpty || url.contains('ui-avatars.com')) return null;
    return ApiConst.imageUrl(url);
  }

  /// Server ba'zan bir maydonda `0`, boshqasida haqiqiy qiymat qaytaradi —
  /// birinchi musbat qiymat olinadi.
  static double _firstPositive(List<dynamic> values) {
    for (final v in values) {
      final d = jsonDouble(v);
      if (d > 0) return d;
    }
    return 0;
  }

  /// `GET /provider/profile` → `profile` + `statistics`.
  static MasterProfileEntity _fromJson(Map<String, dynamic> data) {
    final profile = jsonMap(data['profile'] ?? data['user'] ?? data);
    final stats = jsonMap(data['statistics']);
    final years = jsonInt(profile['experience']);
    final category = profile['category'];
    final kinds = <ServiceKind>[
      for (final c in jsonList(profile['categories'])) CatalogResolver.kindOf(c),
    ];
    if (kinds.isEmpty && category != null) kinds.add(CatalogResolver.kindOf(category));
    return MasterProfileEntity(
      fullName: jsonString(profile['full_name']),
      phone: PhoneUtils.toPlus998(jsonString(profile['phone'])),
      specialties: kinds.toSet().toList(),
      experience: _level(years),
      experienceYears: years,
      about: jsonString(profile['description']),
      verified: jsonBool(profile['is_myid_verified']) || jsonBool(profile['is_verified']),
      completedOrders: _firstPositive([stats['completed_orders'], profile['total_jobs']]).round(),
      rating: _firstPositive([profile['rating'], stats['average_rating'], stats['rating']]),
      reviewsCount: _firstPositive([stats['total_reviews'], profile['reviews_count']]).round(),
      avatarUrl: _avatar(profile['avatar']),
    );
  }

  /// `provider/profile` reytingni `0` qaytarsa (backend xatosi), sharhlar
  /// statistikasidan olinadi (`GET /provider/reviews/summary`).
  Future<MasterProfileEntity> _withRating(MasterProfileEntity profile) async {
    if (profile.rating > 0) return profile;
    try {
      final response = await _dio.get(ApiConst.reviewsSummary);
      final summary = ApiEnvelope.dataMap(response.data);
      final average = jsonDouble(summary['average_rating']);
      if (average <= 0) return profile;
      return profile.copyWith(
        rating: average,
        reviewsCount: profile.reviewsCount > 0 ? profile.reviewsCount : jsonInt(summary['total_reviews']),
      );
    } catch (_) {
      return profile;
    }
  }

  @override
  Future<MasterProfileEntity> getProfile() async {
    if (StaticMode.enabled) {
      await StaticMode.delay(300);
      return _profile;
    }
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.profile);
      return _profile = await _withRating(_fromJson(ApiEnvelope.dataMap(response.data)));
    });
  }

  /// `PUT /provider/profile` — F.I.Sh (MyID bilan tasdiqlangan bo'lsa server
  /// e'tiborsiz qoldiradi), tavsif, tajriba va mutaxassisliklar (`category_ids`).
  /// Saqlangach profil qayta o'qiladi (statistika va kategoriyalar bilan).
  @override
  Future<MasterProfileEntity> updateProfile(MasterProfileEntity profile) async {
    if (StaticMode.enabled) {
      await StaticMode.delay();
      return _profile = profile;
    }
    return dioGuard(() async {
      final categoryIds = await _catalog.categoryIdsOf(profile.specialties);
      final fullName = profile.fullName.trim().isEmpty ? _profile.fullName.trim() : profile.fullName.trim();
      final response = await _dio.put(
        ApiConst.profile,
        data: {
          'full_name': fullName,
          'description': profile.about.trim(),
          'experience': _years(profile),
          if (categoryIds.isNotEmpty) 'category_ids': categoryIds,
          if (categoryIds.isNotEmpty) 'category_id': categoryIds.first,
        },
      );
      ApiEnvelope.ensure(response.data);
      final local = profile.copyWith(
        fullName: fullName,
        experienceYears: _years(profile),
        avatarUrl: _profile.avatarUrl,
      );
      try {
        final fresh = await _dio.get(ApiConst.profile);
        return _profile = await _withRating(_fromJson(ApiEnvelope.dataMap(fresh.data)));
      } catch (_) {
        return _profile = local;
      }
    });
  }

  @override
  Future<MasterProfileEntity> uploadAvatar(String path) async {
    if (StaticMode.enabled) {
      await StaticMode.delay();
      return _profile = _profile.copyWith(avatarUrl: Uri.file(path).toString());
    }
    return dioGuard(() async {
      final form = FormData.fromMap({
        'avatar': await MultipartFile.fromFile(path, filename: path.split(Platform.pathSeparator).last),
      });
      final response = await _dio.post(ApiConst.profileAvatar, data: form);
      final url = _avatar(ApiEnvelope.dataMap(response.data)['avatar_url']);
      return _profile = _profile.copyWith(avatarUrl: url, clearAvatar: url == null);
    });
  }

  @override
  Future<MasterProfileEntity> deleteAvatar() async {
    if (StaticMode.enabled) {
      await StaticMode.delay(300);
      return _profile = _profile.copyWith(clearAvatar: true);
    }
    return dioGuard(() async {
      final response = await _dio.delete(ApiConst.profileAvatar);
      ApiEnvelope.ensure(response.data);
      return _profile = _profile.copyWith(clearAvatar: true);
    });
  }
}
