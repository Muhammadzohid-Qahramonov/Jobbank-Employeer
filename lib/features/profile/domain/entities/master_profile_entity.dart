import '../../../../src.dart';

/// Ish tajribasi (dizayn E1.6 "Tajriba" chiplari, E8.2b): oraliqlar yoki
/// qo'lda kiritilgan yillar ([custom] — "Boshqa" / "Qo'lda").
enum ExperienceLevel { lessThanYear, oneToThree, threeToFive, custom }

/// Usta profili (dizayn E8.1 / E8.2).
class MasterProfileEntity extends Equatable {
  final String fullName;

  /// "+998901234567".
  final String phone;
  final List<ServiceKind> specialties;
  final ExperienceLevel experience;

  /// Ish tajribasi, yil (profil statistikasida "3 yil").
  final int experienceYears;
  final String about;

  /// Hujjatlar tasdiqlangan ("Tasdiqlangan usta").
  final bool verified;
  final int completedOrders;
  final double rating;

  /// Mijozlar qoldirgan sharhlar soni.
  final int reviewsCount;

  /// Profil rasmi (`profile.avatar`); yuklanmagan bo'lsa — `null` (bosh harflar).
  final String? avatarUrl;

  const MasterProfileEntity({
    required this.fullName,
    required this.phone,
    this.specialties = const [],
    this.experience = ExperienceLevel.oneToThree,
    this.experienceYears = 0,
    this.about = '',
    this.verified = false,
    this.completedOrders = 0,
    this.rating = 0,
    this.reviewsCount = 0,
    this.avatarUrl,
  });

  static const empty = MasterProfileEntity(fullName: '', phone: '');

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  /// "Santexnik · Elektrik".
  String specialtiesLabel(String lang) =>
      specialties.map((kind) => kind.specialtyOf(lang)).join(' · ');

  bool get hasAvatar => avatarUrl?.isNotEmpty ?? false;

  MasterProfileEntity copyWith({
    String? fullName,
    List<ServiceKind>? specialties,
    ExperienceLevel? experience,
    int? experienceYears,
    String? about,
    String? avatarUrl,
    bool clearAvatar = false,
    double? rating,
    int? reviewsCount,
  }) {
    return MasterProfileEntity(
      fullName: fullName ?? this.fullName,
      phone: phone,
      specialties: specialties ?? this.specialties,
      experience: experience ?? this.experience,
      experienceYears: experienceYears ?? this.experienceYears,
      about: about ?? this.about,
      verified: verified,
      completedOrders: completedOrders,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      avatarUrl: clearAvatar ? null : (avatarUrl ?? this.avatarUrl),
    );
  }

  @override
  List<Object?> get props => [
        fullName,
        phone,
        specialties,
        experience,
        experienceYears,
        about,
        verified,
        completedOrders,
        rating,
        reviewsCount,
        avatarUrl,
      ];
}
