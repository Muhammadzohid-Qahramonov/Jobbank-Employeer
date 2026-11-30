abstract class AppRoutes {
  // ==================== SPLASH / TANISHTIRUV ====================
  static const String splash = "/splash";
  static const String onboarding = "/onboarding";

  // ==================== KIRISH / RO'YXATDAN O'TISH ====================
  static const String login = "/login";
  static const String otp = "/otp";
  static const String register = "/register";
  static const String reviewPending = "/review-pending";

  // ==================== PASTKI NAVIGATSIYA (tablar) ====================
  static const String home = "/";
  static const String orders = "/orders";
  static const String earnings = "/earnings";
  static const String profile = "/profile";

  // ==================== BUYURTMALAR ====================
  static const String quickRequest = "/request/:number";
  static String quickRequestPath(String number) => "/request/$number";
  static const String orderDetail = "/order/:number";
  static String orderDetailPath(String number) => "/order/$number";
  static const String orderFinish = "/order/:number/finish";
  static String orderFinishPath(String number) => "/order/$number/finish";
  static const String orderDone = "/order/:number/done";
  static String orderDonePath(String number) => "/order/$number/done";
  static const String orderChat = "/order/:number/chat";

  /// Mijozlar bilan suhbatlar ro'yxati.
  static const String chats = "/chats";
  static String orderChatPath(String number) => "/order/$number/chat";

  // ==================== PROFIL BO'LIMLARI ====================
  static const String myServices = "/my-services";
  static const String serviceForm = "/service-form";
  static const String servicePreview = "/service-preview";
  static const String serviceAdded = "/service-added";
  static const String serviceDetail = "/service/:id";
  static String serviceDetailPath(String id) => "/service/$id";
  static const String schedule = "/schedule";
  static const String workArea = "/work-area";
  static const String earningsByService = "/earnings-by-service";
  static const String reviews = "/reviews";
  static const String editProfile = "/edit-profile";
  static const String notifications = "/notifications";
  static const String about = "/about";
  static const String terms = "/terms";
  static const String privacy = "/privacy";
}
