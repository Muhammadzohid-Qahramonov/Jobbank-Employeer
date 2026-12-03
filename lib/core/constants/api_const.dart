/// Backend manzillari — mobil API (`/api/mobile/v1`, Laravel Sanctum Bearer).
///
/// Swagger: https://jobbank.uz/swagger/api-docs.json
/// Javob formati: `{success, message, data}`; xatoda
/// `{success: false, message, errors}` (ba'zan `error`).
abstract class ApiConst {
  // ==================== BASE ====================
  /// `--dart-define=API_BASE_URL=...` bilan almashtiriladi.
  static const String baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://jobbank.uz');
  static const String storageUrl = "$baseUrl/storage/";
  static const String mobileApi = "/api/mobile/v1";

  // ==================== AUTH ====================
  /// Kirish: SMS kod → `loginOtp` (`{user, token}`).
  static const String sendLoginOtp = "$mobileApi/auth/send-otp";
  static const String loginOtp = "$mobileApi/auth/login-otp";

  /// Ro'yxatdan o'tish: SMS kod → `register` (`role = "1"`, `{user, token}`).
  static const String sendRegisterCode = "$mobileApi/auth/send-code";
  static const String register = "$mobileApi/auth/register";

  /// Ro'yxatdan o'tish kodini oldindan tekshirish → `register_token` (60 daq).
  static const String verifyCode = "$mobileApi/auth/verify-code";

  /// MyID SDK kodi → `myid_token` + shaxs ma'lumotlari.
  static const String myId = "$mobileApi/auth/myid";
  static const String refreshToken = "$mobileApi/auth/refresh-token";
  static const String logout = "$mobileApi/auth/logout";

  /// FCM qurilma tokeni: `POST {token, platform, lang}` / `DELETE {token}`.
  static const String deviceToken = "$mobileApi/auth/device-token";

  // ==================== USTA (provider, role = 1) ====================
  static const String provider = "$mobileApi/provider";

  /// Liniya (onlayn) holati: `GET → {in_line}`, `POST {in_line}`.
  static const String lineStatus = "$provider/line/status";
  static const String lineToggle = "$provider/line/toggle";

  /// Profil: `GET → {profile, statistics, recent_orders, ranking}`, `PUT`.
  static const String profile = "$provider/profile";
  static const String profileAvatar = "$provider/profile/avatar";

  /// Bosh sahifa ko'rsatkichlari (bugungi daromad, so'rovlar...).
  static const String dashboard = "$provider/dashboard";

  /// Daromad: `?period=week|month|year|custom&from=&to=`.
  static const String earnings = "$provider/earnings";

  /// Ish hududi `{region_id, district_ids[]}` va ish jadvali.
  static const String workArea = "$provider/work-area";
  static const String schedule = "$provider/schedule";

  /// Usta joylashuvi `{lat, lng}` (tezkor arizalarda masofa uchun).
  static const String location = "$provider/location";

  /// Akkauntni o'chirish: SMS kod → `DELETE {code}`.
  static const String accountSendCode = "$provider/account/send-code";
  static const String account = "$provider/account";

  /// Buyurtmalar: `?status=all|pending|accepted|in_conversation|on_the_way|done|rejected|canceled`.
  static const String orders = "$provider/orders";
  static String order(int id) => "$provider/orders/$id";

  /// Holat: `{status, cancel_reason?, cancel_comment?, final_price?, call_fee?}`.
  static String orderStatus(int id) => "$provider/orders/$id/status";

  /// Bajarilgan ish rasmlari: multipart `photos[]`.
  static String orderMedia(int id) => "$provider/orders/$id/media";
  static String orderMediaItem(int orderId, int mediaId) => "$provider/orders/$orderId/media/$mediaId";

  /// Xizmatlar: `GET ?status=all|active|inactive`, `POST`, `PUT` (multipart'da
  /// `POST + _method=PUT`), `DELETE`.
  static const String services = "$provider/services";
  static String service(int id) => "$provider/services/$id";
  static String serviceImages(int id) => "$provider/services/$id/images";
  static String serviceImage(int id, int imageId) => "$provider/services/$id/images/$imageId";
  static String serviceReviews(int id) => "$provider/services/$id/reviews";

  /// Sharhlar va javob.
  static const String reviews = "$provider/reviews";
  static const String reviewsSummary = "$provider/reviews/summary";
  static String reviewReply(int id) => "$provider/reviews/$id/reply";

  /// Bildirishnomalar.
  static const String notifications = "$provider/notifications";
  static const String notificationsReadAll = "$provider/notifications/mark-all-read";
  static String notificationRead(String id) => "$provider/notifications/$id/read";

  // ==================== TEZKOR BUYURTMALAR (usta) ====================
  static const String quickOrders = "$mobileApi/tezkor/orders";
  static const String quickAvailable = "$quickOrders/available";
  static const String quickMyStats = "$quickOrders/my-stats";
  static String quickAccept(int id) => "$quickOrders/$id/accept";
  static String quickReject(int id) => "$quickOrders/$id/reject";
  static String quickStatus(int id) => "$quickOrders/$id/status";

  // ==================== CHAT (buyurtma bo'yicha, har ikki rol) ====================
  static const String chats = "$mobileApi/user/chats";

  /// Suhbatni "faqat o'zim uchun" o'chirish (`DELETE`).
  static String chat(int orderId) => "$mobileApi/user/chats/$orderId";
  static String orderMessages(int orderId) => "$mobileApi/user/orders/$orderId/messages";
  static String orderMessagesRead(int orderId) => "$mobileApi/user/orders/$orderId/messages/read";

  // ==================== OCHIQ MA'LUMOT ====================
  static const String publicCategories = "$mobileApi/public/categories";
  static const String publicRegions = "$mobileApi/public/regions/regions";
  static const String publicDistricts = "$mobileApi/public/regions/districts";
  static const String publicRegionsByParent = "$mobileApi/public/regions/by-parent";
  static const String appConfig = "$mobileApi/public/app-config";

  /// Real vaqt (Pusher): `{pusher {key, cluster, forceTLS}, channels {provider}}`.
  static const String websocketConfig = "$mobileApi/websocket/config";

  /// Pusher private kanal avtorizatsiyasi (Sanctum Bearer; `socket_id` + `channel_name`).
  static const String broadcastingAuth = "$baseUrl$mobileApi/broadcasting/auth";
  static const String publicStats = "$mobileApi/public/stats";

  /// Bekor qilish / rad etish sabablari: `?role=provider&action=reject|cancel`.
  static const String cancelReasons = "$mobileApi/public/cancel-reasons";

  /// Matnli sahifalar: `provider-terms | privacy | about`.
  static String page(String slug) => "$mobileApi/public/pages/$slug";

  // ==================== HELPERS ====================
  /// Backend `image` maydoni nisbiy yo'l qaytaradi. To'liq URL ga aylantiramiz.
  static String imageUrl(String? path) {
    if (path == null || path.isEmpty) return "";
    if (path.startsWith("http")) return path;
    return "$storageUrl$path";
  }
}
