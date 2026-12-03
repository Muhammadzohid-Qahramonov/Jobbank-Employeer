import 'dart:async';

import 'src.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Push (FCM) — Firebase ishga tushmasa ham ilova ishlayveradi.
  await PushService.initializeFirebase();
  // FCM token konsolga chiqariladi — ilova ochilishini kutdirmaydi.
  unawaited(_printFcmToken());
  await configureDependencies();
  // Push tinglovchilari ilova ochilishi bilanoq (login sahifasida ham) —
  // ochiq ilovada kelgan push konsolda `[Push] foreground: ...` bo'lib ko'rinadi.
  unawaited(sl<PushService>().start());
  // Liquid Glass tab bar shaderlarini oldindan yuklash (mijoz ilovasidagi kabi).
  await UstaBottomNav.precache();
  runApp(const MainApp());
}

/// FCM tokenni konsolga ko'zga tashlanadigan qilib chiqaradi (faqat debug):
/// Firebase konsolidan test push yuborish va backenddagi token bilan
/// solishtirish uchun. iOS simulyatorida APNs yo'q — token chiqmaydi.
Future<void> _printFcmToken() async {
  if (!kDebugMode) return;
  final token = await PushService.fetchToken();
  debugPrint('');
  debugPrint('==================== FCM TOKEN ====================');
  debugPrint(token ?? "olinmadi (yuqoridagi [Push] xabariga qarang)");
  debugPrint('===================================================');
  debugPrint('');
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  /// Statik (demo) rejimda bloc darhol namuna ma'lumot bilan to'ldiriladi.
  static B _start<B extends Bloc<Object?, Object?>>(B bloc, Object event) {
    if (StaticMode.enabled) bloc.add(event);
    return bloc;
  }

  @override
  Widget build(BuildContext context) {
    // Ilova darajasidagi holatlar: til, tema, profil, buyurtmalar, bosh sahifa,
    // ish jadvali/hududi, xizmatlar va bildirishnomalar.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<LanguageBloc>()..add(const LanguageStarted())),
        BlocProvider(create: (_) => sl<ThemeBloc>()..add(const ThemeStarted())),
        // API rejimida ma'lumotlar kirishdan keyin `MainShellPage` da yuklanadi
        // (token bo'lmasa so'rov yubormaslik va takroriy so'rovlarsiz).
        BlocProvider(create: (_) => _start(sl<ProfileBloc>(), const ProfileStarted())),
        BlocProvider(create: (_) => _start(sl<HomeBloc>(), const HomeStarted())),
        BlocProvider(create: (_) => _start(sl<OrdersBloc>(), const OrdersLoaded())),
        BlocProvider(create: (_) => _start(sl<WorkSettingsBloc>(), const WorkSettingsStarted())),
        BlocProvider(create: (_) => _start(sl<MyServicesBloc>(), const MyServicesStarted())),
        BlocProvider(create: (_) => _start(sl<NotificationsBloc>(), const NotificationsStarted())),
        // Chatdagi o'qilmagan xabarlar (AppBar va pastki menyu belgisi).
        BlocProvider(create: (_) => sl<ChatUnreadBloc>()),
        // Push-bildirishnomalar (FCM): token, ilova ichidagi xabar, bosilganda sahifa.
        BlocProvider(create: (_) => sl<PushBloc>()),
      ],
      // Maxsus toastlar (AppToast) uchun.
      child: ToastificationWrapper(
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, themeState) {
            return BlocBuilder<LanguageBloc, LanguageState>(
              builder: (context, languageState) {
                return MaterialApp.router(
                  debugShowCheckedModeBanner: false,
                  title: AppConstants.appName,
                  theme: AppTheme.light,
                  darkTheme: AppTheme.dark,
                  themeMode: themeState.themeMode,
                  routerConfig: sl<AppRouter>().router,
                  builder: (context, child) => BlocListener<LanguageBloc, LanguageState>(
                    // Til o'zgardi — push matnlari shu tilda kelishi uchun
                    // token yangi `lang` bilan serverga qayta yuboriladi.
                    listenWhen: (previous, current) => previous.languageCode != current.languageCode,
                    listener: (_, _) => sl<PushService>().languageChanged(),
                    child: AppLocaleScope(
                      lang: languageState.languageCode,
                      // Matn maydonidan tashqariga (bo'sh joyga, matnga, rasmga)
                      // bosilsa klaviatura yopiladi — butun ilova: sahifalar,
                      // bottom sheet va dialoglar. Tugma va boshqa maydonlar
                      // o'z bosilishini oladi (ular ustun).
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                        child: child ?? const SizedBox.shrink(),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
