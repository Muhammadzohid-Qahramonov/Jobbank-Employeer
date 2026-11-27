import '../../../../src.dart';

/// MyID orqali tasdiqlangan shaxs ma'lumotlari (dizayn E1.5).
class MyIdPersonEntity extends Equatable {
  final String fullName;

  /// "12.05.1993".
  final String birthDate;
  final String phone;

  const MyIdPersonEntity({required this.fullName, required this.birthDate, required this.phone});

  @override
  List<Object?> get props => [fullName, birthDate, phone];
}

/// Ro'yxatdan o'tish arizasi — 4 bosqich ma'lumotlari (dizayn E1.3–E1.9).
class RegistrationEntity extends Equatable {
  /// Kirish sahifasida kiritilgan raqam va ro'yxatdan o'tish SMS kodi
  /// (`POST /auth/register` uchun).
  final String loginPhone;
  final String smsCode;

  // 1-qadam: MyID orqali shaxsni tasdiqlash
  final MyIdPersonEntity? person;

  // 2-qadam: kasb va tajriba
  final List<ServiceKind> specialties;
  final ExperienceLevel experience;

  /// "Boshqa" tanlanganda kiritilgan yillar (1–60).
  final int? experienceYears;
  final bool termsAccepted;

  // 3-qadam: ish hududi
  final String regionSlug;
  final List<String> districts;

  // 4-qadam: ish jadvali
  final List<DaySchedule> days;

  const RegistrationEntity({
    this.loginPhone = '',
    this.smsCode = '',
    this.person,
    this.specialties = const [],
    this.experience = ExperienceLevel.oneToThree,
    this.experienceYears,
    this.termsAccepted = false,
    this.regionSlug = 'toshkent-shahri',
    this.districts = const [],
    this.days = WorkSettingsEntity.allWeekDays,
  });

  String get fullName => person?.fullName ?? '';

  /// Kirishda tasdiqlangan raqam (bo'lmasa — MyID'dagi raqam).
  String get phone => loginPhone.isNotEmpty ? loginPhone : (person?.phone ?? '');

  /// Tajriba, yil (`experience` maydoni uchun).
  int get years => switch (experience) {
        ExperienceLevel.lessThanYear => 0,
        ExperienceLevel.oneToThree => 2,
        ExperienceLevel.threeToFive => 4,
        ExperienceLevel.custom => experienceYears ?? 0,
      };

  RegistrationEntity copyWith({
    String? loginPhone,
    String? smsCode,
    MyIdPersonEntity? person,
    List<ServiceKind>? specialties,
    ExperienceLevel? experience,
    int? experienceYears,
    bool? termsAccepted,
    String? regionSlug,
    List<String>? districts,
    List<DaySchedule>? days,
  }) {
    return RegistrationEntity(
      loginPhone: loginPhone ?? this.loginPhone,
      smsCode: smsCode ?? this.smsCode,
      person: person ?? this.person,
      specialties: specialties ?? this.specialties,
      experience: experience ?? this.experience,
      experienceYears: experienceYears ?? this.experienceYears,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      regionSlug: regionSlug ?? this.regionSlug,
      districts: districts ?? this.districts,
      days: days ?? this.days,
    );
  }

  @override
  List<Object?> get props => [
        loginPhone,
        smsCode,
        person,
        specialties,
        experience,
        experienceYears,
        termsAccepted,
        regionSlug,
        districts,
        days,
      ];
}
