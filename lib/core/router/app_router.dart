import '../../src.dart';

/// Ilovaning root navigatori. Pastki navigatsiyadan tashqaridagi barcha
/// sahifalar, bottom sheet va dialoglar shu navigator ustida ochiladi —
/// ya'ni bottom navigation bar ustidan (uni yopib) ko'rinadi.
final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

@lazySingleton
class AppRouter {
  final GoRouter _router = GoRouter(
    navigatorKey: rootNavigatorKey,
    // STATIK: ilova splash → (birinchi marta tanishtiruv) → kirish (sessiya saqlanmaydi).
    initialLocation: AppRoutes.splash,
    routes: [
      // ==================== Kirish / ro'yxatdan o'tish ====================
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is OtpArgs) return OtpPage(phone: extra.phone, isNewUser: extra.isNewUser);
          return OtpPage(phone: extra is String ? extra : '');
        },
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) {
          final extra = state.extra;
          return RegisterPage(args: extra is RegisterArgs ? extra : null);
        },
      ),
      GoRoute(
        path: AppRoutes.reviewPending,
        builder: (context, state) => const ReviewPendingPage(),
      ),

      // ==================== Pastki navigatsiyali 4 ta tab ====================
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShellPage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.orders,
                builder: (context, state) => const OrdersPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.earnings,
                builder: (context, state) => const EarningsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),

      // ==================== Buyurtmalar (pastki menyu ustidan) ====================
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.quickRequest,
        builder: (context, state) => RequestPage(number: state.pathParameters['number'] ?? ''),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.orderDetail,
        builder: (context, state) =>
            OrderDetailPage(number: state.pathParameters['number'] ?? ''),
        routes: [
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'finish',
            builder: (context, state) =>
                FinishOrderPage(number: state.pathParameters['number'] ?? ''),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'done',
            builder: (context, state) =>
                OrderDonePage(number: state.pathParameters['number'] ?? ''),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'chat',
            builder: (context, state) =>
                OrderChatPage(
                  number: state.pathParameters['number'] ?? '',
                  thread: state.extra is ChatThreadEntity ? state.extra! as ChatThreadEntity : null,
                ),
          ),
        ],
      ),

      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.chats,
        builder: (context, state) => const ChatsPage(),
      ),

      // ==================== Profil bo'limlari ====================
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.myServices,
        builder: (context, state) => const MyServicesPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.serviceForm,
        builder: (context, state) {
          final extra = state.extra;
          return ServiceFormPage(service: extra is MasterServiceEntity ? extra : null);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.about,
        builder: (context, state) => const AboutPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.terms,
        builder: (context, state) => const LegalPage(kind: LegalKind.terms),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.privacy,
        builder: (context, state) => const LegalPage(kind: LegalKind.privacy),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.servicePreview,
        builder: (context, state) => ServicePreviewPage(service: state.extra! as MasterServiceEntity),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.serviceAdded,
        builder: (context, state) => ServiceAddedPage(service: state.extra! as MasterServiceEntity),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.serviceDetail,
        builder: (context, state) => ServiceDetailPage(id: state.pathParameters['id']!),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.schedule,
        builder: (context, state) => const SchedulePage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.workArea,
        builder: (context, state) => const WorkAreaPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.earningsByService,
        builder: (context, state) => const EarningsByServicePage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.reviews,
        builder: (context, state) => const ReviewsPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.editProfile,
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsPage(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundPage(),
  );

  GoRouter get router => _router;
}
