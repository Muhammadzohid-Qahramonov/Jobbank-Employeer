abstract class AppConstants {
  static const String appName = 'Jobbank Usta';

  /// Ilova versiyasi (splash ostida ko'rsatiladi).
  static const String appVersion = '1.0.0';
  static const int appBuild = 12;

  /// Majburiy yangilanish (dizayn E0.4). API: serverdan keladi.
  static const bool forceUpdate = false;
  static const String latestVersion = '1.1.0';
  static const String storeUrl = 'https://play.google.com/store/apps/details?id=uz.jobbank.usta';

  /// Tanishtiruv ko'rilganini saqlash kaliti.
  static const String onboardingSeenKey = 'onboarding_seen';

  // Qo'llab-quvvatlash (saytdagi kontaktlar)
  static const String supportPhone = '+998884455544';
  static const String supportPhoneLabel = '+998 88 445 55 44';
  static const String email = 'info@jobbank.uz';

  /// Telegram'dagi qo'llab-quvvatlash boti (dizayn E10.12).
  static const String supportTelegram = 'jobbank_usta_bot';

  static const String termsUrl = 'https://jobbank.uz/terms';
  static const String websiteUrl = 'https://jobbank.uz';

  /// Ro'yxatdan o'tishda yuboriladigan rol: 1 = xizmat ko'rsatuvchi (usta).
  static const String providerRole = '1';

  /// SMS kod uzunligi.
  /// Mobil API SMS kodi 4 xonali (`^[0-9]{4}$`).
  static const int otpLength = 4;

  /// SMS kodni qayta yuborishgacha kutish (soniya).
  static const int otpResendSeconds = 60;

  /// Tezkor buyurtmaga javob berish vaqti (soniya).
  static const int quickOrderSeconds = 60;

  /// Ishdan keyingi rasmlar soni chegarasi.
  static const int maxWorkPhotos = 5;

  /// Xizmatga biriktiriladigan namuna rasmlari (dizayn E4.2 "Rasmlar (3/6)").
  static const int maxServicePhotos = 6;
}
