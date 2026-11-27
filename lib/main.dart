import 'src.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Ilova darajasidagi holatlar: til, tema, profil, buyurtmalar, bosh sahifa,
    // ish jadvali/hududi, xizmatlar va bildirishnomalar.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<LanguageBloc>()..add(const LanguageStarted())),
        BlocProvider(create: (_) => sl<ThemeBloc>()..add(const ThemeStarted())),
        BlocProvider(create: (_) => sl<ProfileBloc>()..add(const ProfileStarted())),
        BlocProvider(create: (_) => sl<HomeBloc>()..add(const HomeStarted())),
        BlocProvider(create: (_) => sl<OrdersBloc>()..add(const OrdersLoaded())),
        BlocProvider(create: (_) => sl<WorkSettingsBloc>()..add(const WorkSettingsStarted())),
        BlocProvider(create: (_) => sl<MyServicesBloc>()..add(const MyServicesStarted())),
        BlocProvider(create: (_) => sl<NotificationsBloc>()..add(const NotificationsStarted())),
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
