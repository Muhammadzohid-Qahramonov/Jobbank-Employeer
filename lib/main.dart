import 'src.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  // Liquid Glass tab bar shaderlarini oldindan yuklash (mijoz ilovasidagi kabi).
  await UstaBottomNav.precache();
  runApp(const MainApp());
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
                  builder: (context, child) => AppLocaleScope(
                    lang: languageState.languageCode,
                    child: child ?? const SizedBox.shrink(),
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
