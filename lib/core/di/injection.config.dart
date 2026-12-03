// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:jobbank_employeer/core/di/injection.dart' as _i601;
import 'package:jobbank_employeer/core/network/cookie_store.dart' as _i1013;
import 'package:jobbank_employeer/core/network/dio_client.dart' as _i160;
import 'package:jobbank_employeer/core/router/app_router.dart' as _i337;
import 'package:jobbank_employeer/core/services/%20network_info_plus_service.dart'
    as _i248;
import 'package:jobbank_employeer/core/services/file_picker_service.dart'
    as _i148;
import 'package:jobbank_employeer/core/services/flutter_secure_storage.dart'
    as _i645;
import 'package:jobbank_employeer/core/services/geolocator_service.dart'
    as _i781;
import 'package:jobbank_employeer/core/services/image_picker_service.dart'
    as _i668;
import 'package:jobbank_employeer/core/services/path_provider_service.dart'
    as _i657;
import 'package:jobbank_employeer/core/services/permission_handler_service.dart'
    as _i761;
import 'package:jobbank_employeer/core/services/phone_caller_service.dart'
    as _i960;
import 'package:jobbank_employeer/core/services/shared_preferences_service.dart'
    as _i293;
import 'package:jobbank_employeer/core/services/url_launcher_service.dart'
    as _i640;
import 'package:jobbank_employeer/features/auth/data/data_source/auth_remote_data_source.dart'
    as _i365;
import 'package:jobbank_employeer/features/auth/data/repository/auth_repository_impl.dart'
    as _i620;
import 'package:jobbank_employeer/features/auth/domain/usecase/auth_usecases.dart'
    as _i757;
import 'package:jobbank_employeer/features/auth/presentation/bloc/login/login_bloc.dart'
    as _i1065;
import 'package:jobbank_employeer/features/auth/presentation/bloc/register/register_bloc.dart'
    as _i258;
import 'package:jobbank_employeer/features/earnings/data/data_source/earnings_remote_data_source.dart'
    as _i288;
import 'package:jobbank_employeer/features/earnings/data/repository/earnings_repository_impl.dart'
    as _i621;
import 'package:jobbank_employeer/features/earnings/domain/usecase/earnings_usecases.dart'
    as _i307;
import 'package:jobbank_employeer/features/earnings/presentation/bloc/earnings/earnings_bloc.dart'
    as _i597;
import 'package:jobbank_employeer/features/home/data/data_source/home_remote_data_source.dart'
    as _i115;
import 'package:jobbank_employeer/features/home/data/repository/home_repository_impl.dart'
    as _i981;
import 'package:jobbank_employeer/features/home/domain/usecase/home_usecases.dart'
    as _i689;
import 'package:jobbank_employeer/features/home/presentation/bloc/home/home_bloc.dart'
    as _i392;
import 'package:jobbank_employeer/features/notifications/data/data_source/notifications_remote_data_source.dart'
    as _i145;
import 'package:jobbank_employeer/features/notifications/data/repository/notifications_repository_impl.dart'
    as _i956;
import 'package:jobbank_employeer/features/notifications/domain/usecase/notifications_usecases.dart'
    as _i323;
import 'package:jobbank_employeer/features/notifications/presentation/bloc/notifications/notifications_bloc.dart'
    as _i932;
import 'package:jobbank_employeer/features/orders/data/data_source/orders_remote_data_source.dart'
    as _i271;
import 'package:jobbank_employeer/features/orders/data/repository/orders_repository_impl.dart'
    as _i1021;
import 'package:jobbank_employeer/features/orders/domain/usecase/orders_usecases.dart'
    as _i629;
import 'package:jobbank_employeer/features/orders/presentation/bloc/chat/chat_bloc.dart'
    as _i268;
import 'package:jobbank_employeer/features/orders/presentation/bloc/orders/orders_bloc.dart'
    as _i1038;
import 'package:jobbank_employeer/features/profile/data/data_source/profile_remote_data_source.dart'
    as _i994;
import 'package:jobbank_employeer/features/profile/data/repository/profile_repository_impl.dart'
    as _i600;
import 'package:jobbank_employeer/features/profile/domain/usecase/profile_usecases.dart'
    as _i426;
import 'package:jobbank_employeer/features/profile/presentation/bloc/profile/profile_bloc.dart'
    as _i236;
import 'package:jobbank_employeer/features/reviews/data/data_source/reviews_remote_data_source.dart'
    as _i92;
import 'package:jobbank_employeer/features/reviews/data/repository/reviews_repository_impl.dart'
    as _i1030;
import 'package:jobbank_employeer/features/reviews/domain/usecase/reviews_usecases.dart'
    as _i836;
import 'package:jobbank_employeer/features/reviews/presentation/bloc/reviews/reviews_bloc.dart'
    as _i726;
import 'package:jobbank_employeer/features/services/data/data_source/my_services_remote_data_source.dart'
    as _i144;
import 'package:jobbank_employeer/features/services/data/repository/my_services_repository_impl.dart'
    as _i515;
import 'package:jobbank_employeer/features/services/domain/usecase/my_services_usecases.dart'
    as _i447;
import 'package:jobbank_employeer/features/services/presentation/bloc/my_services/my_services_bloc.dart'
    as _i72;
import 'package:jobbank_employeer/features/settings/data/data_source/settings_local_data_source.dart'
    as _i392;
import 'package:jobbank_employeer/features/settings/data/repository/settings_repository_impl.dart'
    as _i118;
import 'package:jobbank_employeer/features/settings/domain/usecase/get_saved_language_usecase.dart'
    as _i569;
import 'package:jobbank_employeer/features/settings/domain/usecase/save_language_usecase.dart'
    as _i104;
import 'package:jobbank_employeer/features/settings/domain/usecase/theme_mode_usecases.dart'
    as _i300;
import 'package:jobbank_employeer/features/settings/presentation/bloc/language/language_bloc.dart'
    as _i715;
import 'package:jobbank_employeer/features/settings/presentation/bloc/theme/theme_bloc.dart'
    as _i847;
import 'package:jobbank_employeer/features/work/data/data_source/work_remote_data_source.dart'
    as _i466;
import 'package:jobbank_employeer/features/work/data/repository/work_repository_impl.dart'
    as _i892;
import 'package:jobbank_employeer/features/work/domain/usecase/work_usecases.dart'
    as _i355;
import 'package:jobbank_employeer/features/work/presentation/bloc/work_settings/work_settings_bloc.dart'
    as _i803;
import 'package:jobbank_employeer/src.dart' as _i603;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final initModels = _$InitModels();
    final dioClient = _$DioClient();
    await gh.factoryAsync<_i603.SharedPreferences>(
      () => initModels.prefs,
      preResolve: true,
    );
    gh.lazySingleton<_i603.NetworkInfo>(() => initModels.networkInfo);
    gh.lazySingleton<_i603.FilePicker>(() => initModels.filePicker);
    gh.lazySingleton<_i603.ImagePicker>(() => initModels.imagePicker);
    gh.lazySingleton<_i337.AppRouter>(() => _i337.AppRouter());
    gh.lazySingleton<_i645.SecureStorageService>(
      () => _i645.SecureStorageService(),
    );
    gh.lazySingleton<_i781.GeolocatorService>(() => _i781.GeolocatorService());
    gh.lazySingleton<_i657.PathProviderService>(
      () => _i657.PathProviderService(),
    );
    gh.lazySingleton<_i761.PermissionHandlerService>(
      () => _i761.PermissionHandlerService(),
    );
    gh.lazySingleton<_i960.PhoneCallerService>(
      () => _i960.PhoneCallerService(),
    );
    gh.lazySingleton<_i640.UrlLauncherService>(
      () => _i640.UrlLauncherService(),
    );
    gh.lazySingleton<_i293.SharedPreferencesService>(
      () => _i293.SharedPreferencesService(pref: gh<_i603.SharedPreferences>()),
    );
    gh.lazySingleton<_i668.ImagePickerService>(
      () => _i668.ImagePickerService(picker: gh<_i603.ImagePicker>()),
    );
    gh.lazySingleton<_i1013.CookieStore>(
      () => _i1013.CookieStore(gh<_i603.SharedPreferencesService>()),
    );
    gh.lazySingleton<_i248.NetWorkInfoPlusService>(
      () => _i248.NetWorkInfoPlusService(info: gh<_i603.NetworkInfo>()),
    );
    gh.lazySingleton<_i392.SettingsLocalDataSource>(
      () => _i392.SettingsLocalDataSourceImpl(
        gh<_i603.SharedPreferencesService>(),
      ),
    );
    gh.lazySingleton<_i603.AuthTokenStore>(
      () => _i603.AuthTokenStore(gh<_i603.SecureStorageService>()),
    );
    gh.lazySingleton<_i603.Dio>(
      () => dioClient.provideDio(gh<_i603.CookieStore>(), gh<_i603.AuthTokenStore>()),
    );
    gh.lazySingleton<_i603.CatalogResolver>(
      () => _i603.CatalogResolver(gh<_i603.Dio>()),
    );
    gh.lazySingleton<_i603.AppConfigService>(
      () => _i603.AppConfigService(gh<_i603.Dio>()),
    );
    gh.lazySingleton<_i603.RealtimeClient>(
      () => _i603.RealtimeClient(
        gh<_i603.Dio>(),
        gh<_i603.AppConfigService>(),
        gh<_i603.AuthTokenStore>(),
      ),
    );
    gh.lazySingleton<_i603.SettingsRepository>(
      () => _i118.SettingsRepositoryImpl(gh<_i603.SettingsLocalDataSource>()),
    );
    gh.lazySingleton<_i148.FilePickerService>(
      () => _i148.FilePickerService(picker: gh<_i603.FilePicker>()),
    );
    gh.lazySingleton<_i288.EarningsRemoteDataSource>(
      () => _i288.EarningsRemoteDataSourceImpl(gh<_i603.Dio>()),
    );
    gh.lazySingleton<_i115.HomeRemoteDataSource>(
      () => _i115.HomeRemoteDataSourceImpl(
        gh<_i603.Dio>(),
        gh<_i603.GeolocatorService>(),
      ),
    );
    gh.lazySingleton<_i144.MyServicesRemoteDataSource>(
      () => _i144.MyServicesRemoteDataSourceImpl(
        gh<_i603.Dio>(),
        gh<_i603.CatalogResolver>(),
      ),
    );
    gh.lazySingleton<_i365.AuthRemoteDataSource>(
      () => _i365.AuthRemoteDataSourceImpl(
        gh<_i603.Dio>(),
        gh<_i603.AuthTokenStore>(),
        gh<_i603.CatalogResolver>(),
        gh<_i603.PushService>(),
      ),
    );
    gh.lazySingleton<_i466.WorkRemoteDataSource>(
      () => _i466.WorkRemoteDataSourceImpl(
        gh<_i603.Dio>(),
        gh<_i603.CatalogResolver>(),
      ),
    );
    gh.lazySingleton<_i271.OrdersRemoteDataSource>(
      () => _i271.OrdersRemoteDataSourceImpl(
        gh<_i603.Dio>(),
        gh<_i603.RealtimeClient>(),
      ),
    );
    gh.lazySingleton<_i569.GetSavedLanguageUseCase>(
      () => _i569.GetSavedLanguageUseCase(gh<_i603.SettingsRepository>()),
    );
    gh.lazySingleton<_i104.SaveLanguageUseCase>(
      () => _i104.SaveLanguageUseCase(gh<_i603.SettingsRepository>()),
    );
    gh.lazySingleton<_i300.GetThemeModeUseCase>(
      () => _i300.GetThemeModeUseCase(gh<_i603.SettingsRepository>()),
    );
    gh.lazySingleton<_i300.SaveThemeModeUseCase>(
      () => _i300.SaveThemeModeUseCase(gh<_i603.SettingsRepository>()),
    );
    gh.lazySingleton<_i603.AuthRepository>(
      () => _i620.AuthRepositoryImpl(gh<_i603.AuthRemoteDataSource>()),
    );
    gh.lazySingleton<_i92.ReviewsRemoteDataSource>(
      () => _i92.ReviewsRemoteDataSourceImpl(gh<_i603.Dio>()),
    );
    gh.lazySingleton<_i603.EarningsRepository>(
      () => _i621.EarningsRepositoryImpl(gh<_i603.EarningsRemoteDataSource>()),
    );
    gh.lazySingleton<_i994.ProfileRemoteDataSource>(
      () => _i994.ProfileRemoteDataSourceImpl(
        gh<_i603.Dio>(),
        gh<_i603.CatalogResolver>(),
      ),
    );
    gh.lazySingleton<_i603.OrdersRepository>(
      () => _i1021.OrdersRepositoryImpl(gh<_i603.OrdersRemoteDataSource>()),
    );
    gh.lazySingleton<_i603.GetChatsUseCase>(
      () => _i603.GetChatsUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.lazySingleton<_i603.DeleteChatUseCase>(
      () => _i603.DeleteChatUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.lazySingleton<_i603.WatchChatUseCase>(
      () => _i603.WatchChatUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.lazySingleton<_i603.WatchChatsUseCase>(
      () => _i603.WatchChatsUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.lazySingleton<_i603.WatchOrdersUseCase>(
      () => _i603.WatchOrdersUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.lazySingleton<_i603.WatchRealtimeReconnectUseCase>(
      () => _i603.WatchRealtimeReconnectUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.factory<_i603.ChatUnreadBloc>(
      () => _i603.ChatUnreadBloc(
        gh<_i603.GetChatsUseCase>(),
        gh<_i603.WatchChatsUseCase>(),
        gh<_i603.WatchRealtimeReconnectUseCase>(),
      ),
    );
    gh.factory<_i603.ChatsBloc>(
      () => _i603.ChatsBloc(
        gh<_i603.GetChatsUseCase>(),
        gh<_i603.DeleteChatUseCase>(),
        gh<_i603.WatchChatsUseCase>(),
        gh<_i603.WatchRealtimeReconnectUseCase>(),
      ),
    );
    gh.factory<_i847.ThemeBloc>(
      () => _i847.ThemeBloc(
        gh<_i603.GetThemeModeUseCase>(),
        gh<_i603.SaveThemeModeUseCase>(),
      ),
    );
    gh.lazySingleton<_i603.ProfileRepository>(
      () => _i600.ProfileRepositoryImpl(gh<_i603.ProfileRemoteDataSource>()),
    );
    gh.lazySingleton<_i145.NotificationsRemoteDataSource>(
      () => _i145.NotificationsRemoteDataSourceImpl(
        gh<_i603.Dio>(),
        gh<_i603.RealtimeClient>(),
      ),
    );
    gh.lazySingleton<_i603.WorkRepository>(
      () => _i892.WorkRepositoryImpl(gh<_i603.WorkRemoteDataSource>()),
    );
    gh.lazySingleton<_i603.MyServicesRepository>(
      () => _i515.MyServicesRepositoryImpl(
        gh<_i603.MyServicesRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i757.SendCodeUseCase>(
      () => _i757.SendCodeUseCase(gh<_i603.AuthRepository>()),
    );
    gh.lazySingleton<_i757.VerifyCodeUseCase>(
      () => _i757.VerifyCodeUseCase(gh<_i603.AuthRepository>()),
    );
    gh.lazySingleton<_i757.SubmitRegistrationUseCase>(
      () => _i757.SubmitRegistrationUseCase(gh<_i603.AuthRepository>()),
    );
    gh.lazySingleton<_i603.NotificationsRepository>(
      () => _i956.NotificationsRepositoryImpl(
        gh<_i603.NotificationsRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i447.GetMyServicesUseCase>(
      () => _i447.GetMyServicesUseCase(gh<_i603.MyServicesRepository>()),
    );
    gh.lazySingleton<_i447.SaveMyServiceUseCase>(
      () => _i447.SaveMyServiceUseCase(gh<_i603.MyServicesRepository>()),
    );
    gh.lazySingleton<_i447.SetServiceActiveUseCase>(
      () => _i447.SetServiceActiveUseCase(gh<_i603.MyServicesRepository>()),
    );
    gh.lazySingleton<_i447.DeleteMyServiceUseCase>(
      () => _i447.DeleteMyServiceUseCase(gh<_i603.MyServicesRepository>()),
    );
    gh.lazySingleton<_i323.GetNotificationsUseCase>(
      () => _i323.GetNotificationsUseCase(gh<_i603.NotificationsRepository>()),
    );
    gh.lazySingleton<_i603.WatchNotificationsUseCase>(
      () => _i603.WatchNotificationsUseCase(gh<_i603.NotificationsRepository>()),
    );
    gh.lazySingleton<_i323.MarkNotificationsReadUseCase>(
      () => _i323.MarkNotificationsReadUseCase(
        gh<_i603.NotificationsRepository>(),
      ),
    );
    gh.lazySingleton<_i323.MarkNotificationReadUseCase>(
      () => _i323.MarkNotificationReadUseCase(
        gh<_i603.NotificationsRepository>(),
      ),
    );
    gh.lazySingleton<_i603.ReviewsRepository>(
      () => _i1030.ReviewsRepositoryImpl(gh<_i603.ReviewsRemoteDataSource>()),
    );
    gh.lazySingleton<_i836.GetReviewsUseCase>(
      () => _i836.GetReviewsUseCase(gh<_i603.ReviewsRepository>()),
    );
    gh.lazySingleton<_i836.ReplyReviewUseCase>(
      () => _i836.ReplyReviewUseCase(gh<_i603.ReviewsRepository>()),
    );
    gh.lazySingleton<_i629.GetOrdersUseCase>(
      () => _i629.GetOrdersUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.lazySingleton<_i629.AcceptOrderUseCase>(
      () => _i629.AcceptOrderUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.lazySingleton<_i629.RejectOrderUseCase>(
      () => _i629.RejectOrderUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.lazySingleton<_i629.StartOrderUseCase>(
      () => _i629.StartOrderUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.lazySingleton<_i629.FinishOrderUseCase>(
      () => _i629.FinishOrderUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.lazySingleton<_i629.GetOrderChatUseCase>(
      () => _i629.GetOrderChatUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.lazySingleton<_i629.SendChatMessageUseCase>(
      () => _i629.SendChatMessageUseCase(gh<_i603.OrdersRepository>()),
    );
    gh.lazySingleton<_i603.HomeRepository>(
      () => _i981.HomeRepositoryImpl(gh<_i603.HomeRemoteDataSource>()),
    );
    gh.lazySingleton<_i355.GetWorkSettingsUseCase>(
      () => _i355.GetWorkSettingsUseCase(gh<_i603.WorkRepository>()),
    );
    gh.lazySingleton<_i355.SaveWorkSettingsUseCase>(
      () => _i355.SaveWorkSettingsUseCase(gh<_i603.WorkRepository>()),
    );
    gh.factory<_i715.LanguageBloc>(
      () => _i715.LanguageBloc(
        gh<_i603.GetSavedLanguageUseCase>(),
        gh<_i603.SaveLanguageUseCase>(),
      ),
    );
    gh.factory<_i803.WorkSettingsBloc>(
      () => _i803.WorkSettingsBloc(
        gh<_i603.GetWorkSettingsUseCase>(),
        gh<_i603.SaveWorkSettingsUseCase>(),
      ),
    );
    gh.lazySingleton<_i307.GetEarningsUseCase>(
      () => _i307.GetEarningsUseCase(gh<_i603.EarningsRepository>()),
    );
    gh.factory<_i1065.LoginBloc>(
      () => _i1065.LoginBloc(
        gh<_i603.SendCodeUseCase>(),
        gh<_i603.VerifyCodeUseCase>(),
      ),
    );
    gh.factory<_i268.ChatBloc>(
      () => _i268.ChatBloc(
        gh<_i603.GetOrderChatUseCase>(),
        gh<_i603.SendChatMessageUseCase>(),
        gh<_i603.WatchChatUseCase>(),
        gh<_i603.WatchRealtimeReconnectUseCase>(),
      ),
    );
    gh.lazySingleton<_i426.GetProfileUseCase>(
      () => _i426.GetProfileUseCase(gh<_i603.ProfileRepository>()),
    );
    gh.lazySingleton<_i426.UpdateProfileUseCase>(
      () => _i426.UpdateProfileUseCase(gh<_i603.ProfileRepository>()),
    );
    gh.factory<_i72.MyServicesBloc>(
      () => _i72.MyServicesBloc(
        gh<_i603.GetMyServicesUseCase>(),
        gh<_i603.SaveMyServiceUseCase>(),
        gh<_i603.SetServiceActiveUseCase>(),
        gh<_i603.DeleteMyServiceUseCase>(),
      ),
    );
    gh.factory<_i1038.OrdersBloc>(
      () => _i1038.OrdersBloc(
        gh<_i603.GetOrdersUseCase>(),
        gh<_i603.AcceptOrderUseCase>(),
        gh<_i603.RejectOrderUseCase>(),
        gh<_i603.StartOrderUseCase>(),
        gh<_i603.FinishOrderUseCase>(),
        gh<_i603.WatchOrdersUseCase>(),
        gh<_i603.WatchRealtimeReconnectUseCase>(),
      ),
    );
    gh.factory<_i932.NotificationsBloc>(
      () => _i932.NotificationsBloc(
        gh<_i603.GetNotificationsUseCase>(),
        gh<_i603.MarkNotificationsReadUseCase>(),
        gh<_i603.MarkNotificationReadUseCase>(),
        gh<_i603.WatchNotificationsUseCase>(),
        gh<_i603.WatchRealtimeReconnectUseCase>(),
      ),
    );
    gh.factory<_i236.ProfileBloc>(
      () => _i236.ProfileBloc(
        gh<_i603.GetProfileUseCase>(),
        gh<_i603.UpdateProfileUseCase>(),
      ),
    );
    gh.lazySingleton<_i689.GetDashboardUseCase>(
      () => _i689.GetDashboardUseCase(gh<_i603.HomeRepository>()),
    );
    gh.lazySingleton<_i603.PushService>(
      () => _i603.PushService(gh<_i603.Dio>(), gh<_i603.AuthTokenStore>()),
    );
    gh.factory<_i603.PushBloc>(() => _i603.PushBloc(gh<_i603.PushService>()));
    gh.lazySingleton<_i603.ReportLocationUseCase>(
      () => _i603.ReportLocationUseCase(gh<_i603.HomeRepository>()),
    );
    gh.lazySingleton<_i689.SetOnlineUseCase>(
      () => _i689.SetOnlineUseCase(gh<_i603.HomeRepository>()),
    );
    gh.factory<_i597.EarningsBloc>(
      () => _i597.EarningsBloc(gh<_i603.GetEarningsUseCase>()),
    );
    gh.factory<_i258.RegisterBloc>(
      () => _i258.RegisterBloc(gh<_i603.SubmitRegistrationUseCase>()),
    );
    gh.factory<_i726.ReviewsBloc>(
      () => _i726.ReviewsBloc(
        gh<_i603.GetReviewsUseCase>(),
        gh<_i603.ReplyReviewUseCase>(),
      ),
    );
    gh.factory<_i392.HomeBloc>(
      () => _i392.HomeBloc(
        gh<_i603.GetDashboardUseCase>(),
        gh<_i603.SetOnlineUseCase>(),
        gh<_i603.ReportLocationUseCase>(),
      ),
    );
    return this;
  }
}

class _$InitModels extends _i601.InitModels {}

class _$DioClient extends _i160.DioClient {}
