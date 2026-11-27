import '../../../../src.dart';

abstract interface class ProfileRemoteDataSource {
  Future<MasterProfileEntity> getProfile();

  Future<MasterProfileEntity> updateProfile(MasterProfileEntity profile);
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

  /// `GET /provider/profile` → `profile` + `statistics`.
  static MasterProfileEntity _fromJson(Map<String, dynamic> data) {
    final profile = jsonMap(data['profile'] ?? data['user'] ?? data);
    final stats = jsonMap(data['statistics']);
    final years = jsonInt(profile['experience']);
    final category = profile['category'];
    return MasterProfileEntity(
      fullName: jsonString(profile['full_name']),
      phone: PhoneUtils.toPlus998(jsonString(profile['phone'])),
      specialties: category == null ? const [] : [CatalogResolver.kindOf(category)],
      experience: _level(years),
      experienceYears: years,
      about: jsonString(profile['description']),
      verified: jsonBool(profile['is_verified']),
      completedOrders: jsonInt(stats['completed_orders'] ?? profile['total_jobs']),
      rating: jsonDouble(profile['rating'] ?? stats['average_rating']),
      reviewsCount: jsonInt(stats['total_reviews']),
    );
  }

  @override
  Future<MasterProfileEntity> getProfile() async {
    if (StaticMode.enabled) {
      await StaticMode.delay(300);
      return _profile;
    }
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.profile);
      return _profile = _fromJson(ApiEnvelope.dataMap(response.data));
    });
  }

  /// `PUT /provider/profile` — F.I.Sh, tavsif, tajriba va asosiy yo'nalish
  /// (API bitta `category_id` qabul qiladi — birinchi mutaxassislik).
  @override
  Future<MasterProfileEntity> updateProfile(MasterProfileEntity profile) async {
    if (StaticMode.enabled) {
      await StaticMode.delay();
      return _profile = profile;
    }
    return dioGuard(() async {
      final categoryId =
          profile.specialties.isEmpty ? null : await _catalog.categoryIdOf(profile.specialties.first);
      final response = await _dio.put(
        ApiConst.profile,
        data: {
          'full_name': profile.fullName.trim(),
          'description': profile.about.trim(),
          'experience': _years(profile),
          if (categoryId != null) 'category_id': categoryId,
        },
      );
      ApiEnvelope.ensure(response.data);
      // API faqat bitta yo'nalishni saqlaydi — qolganlari sessiya davomida lokal.
      return _profile = MasterProfileEntity(
        fullName: profile.fullName,
        phone: _profile.phone,
        specialties: profile.specialties,
        experience: profile.experience,
        experienceYears: _years(profile),
        about: profile.about,
        verified: _profile.verified,
        completedOrders: _profile.completedOrders,
        rating: _profile.rating,
        reviewsCount: _profile.reviewsCount,
      );
    });
  }
}
