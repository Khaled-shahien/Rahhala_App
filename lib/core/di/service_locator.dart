import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rahhala_app/core/analytics/analytics_service.dart';
import 'package:rahhala_app/core/analytics/firebase_analytics_service.dart';
import 'package:rahhala_app/core/auth/auth_session_service.dart';
import 'package:rahhala_app/core/constants/app_constants.dart';
import 'package:rahhala_app/core/crash/app_error_reporter.dart';
import 'package:rahhala_app/core/crash/crash_reporting_service.dart';
import 'package:rahhala_app/core/crash/firebase_crash_reporting_service.dart';
import 'package:rahhala_app/core/logging/app_logger.dart';
import 'package:rahhala_app/core/config/app_config.dart';
import 'package:rahhala_app/core/auth/session_manager.dart';
import 'package:rahhala_app/core/localization/app_messages.dart';
import 'package:rahhala_app/core/network/unauthorized_interceptor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:rahhala_app/core/services/image_picker_service.dart';
import 'package:rahhala_app/core/services/image_picker_service_impl.dart';
import 'package:rahhala_app/core/theme/theme_controller.dart';
import 'package:rahhala_app/features/home/data/datasource/home_remote_data_source.dart';
import 'package:rahhala_app/features/home/data/repositories/home_repository_impl.dart';
import 'package:rahhala_app/features/home/domain/repositories/home_repository.dart';
import 'package:rahhala_app/features/home/presentation/details_cubit/place_details_cubit.dart';
import 'package:rahhala_app/features/home/presentation/details_cubit/review_cubit.dart';
import 'package:rahhala_app/features/home/presentation/cubit/favourites_cubit.dart';
import 'package:rahhala_app/features/image_search/data/repositories/image_search_repository_impl.dart';
import 'package:rahhala_app/features/image_search/data/services/image_acquisition_service_impl.dart';
import 'package:rahhala_app/features/image_search/domain/image_search_cubit.dart';
import 'package:rahhala_app/features/image_search/domain/image_search_repository.dart';
import 'package:rahhala_app/features/image_search/domain/services/image_acquisition_service.dart';
import 'package:rahhala_app/features/nearby/data/datasource/nearby_remote_data_source.dart';
import 'package:rahhala_app/features/nearby/data/repositories/nearby_repository_impl.dart';
import 'package:rahhala_app/features/nearby/data/services/geolocator_location_service.dart';
import 'package:rahhala_app/features/nearby/domain/cubit/nearby_cubit.dart';
import 'package:rahhala_app/features/nearby/domain/repositories/nearby_repository.dart';
import 'package:rahhala_app/features/nearby/domain/services/location_service.dart';
import 'package:rahhala_app/features/trip_history/data/file_trip_store.dart';
import 'package:rahhala_app/features/trip_history/data/repositories/trip_history_repository_impl.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_creation_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_plan_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/entities/trip.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_store.dart';
import 'package:rahhala_app/features/trip_history/domain/cubits/trip_history_cubit.dart';
import 'package:rahhala_app/features/trip_history/domain/trip_history_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rahhala_app/core/localization/app_locale_controller.dart';
import 'package:rahhala_app/core/startup/app_bootstrap_cubit.dart';
import 'package:rahhala_app/core/startup/app_bootstrap_service.dart';

import 'package:rahhala_app/core/network/api_consumer.dart';
import 'package:rahhala_app/core/network/dio_consumer.dart';
import 'package:rahhala_app/features/auth/data/repositories/auth_repository.dart';
import 'package:rahhala_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:rahhala_app/features/auth/domain/forgot_password/forgot_password_cubit.dart';
import 'package:rahhala_app/features/auth/domain/login/login_cubit.dart';
import 'package:rahhala_app/features/auth/domain/register/register_cubit.dart';
import 'package:rahhala_app/features/auth/domain/reset_password/reset_password_cubit.dart';
import 'package:rahhala_app/features/auth/domain/usecases/post_login_session_use_case.dart';
import 'package:rahhala_app/features/auth/domain/verify_otp/verify_otp_cubit.dart';
import 'package:rahhala_app/core/utils/token_storage.dart';
import 'package:rahhala_app/core/utils/user_session.dart';
import 'package:rahhala_app/core/network/api_interceptors.dart';
import 'package:rahhala_app/core/network/retry_interceptor.dart';

import 'package:rahhala_app/features/profile/data/repositories/user_repository.dart';
import 'package:rahhala_app/features/profile/data/repositories/user_repository_impl.dart';
import 'package:rahhala_app/features/profile/domain/profile/profile_cubit.dart';
import 'package:rahhala_app/features/profile/domain/edit_profile/edit_profile_cubit.dart';
import 'package:rahhala_app/features/profile/domain/usecases/profile_photo_upload_use_case.dart';
import 'package:rahhala_app/features/onboarding/data/repositories/shared_preferences_onboarding_repository.dart';
import 'package:rahhala_app/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:rahhala_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';

import 'package:rahhala_app/features/ai_recommendation/data/repositories/gemini_repository.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/gemini_repository_impl.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/trip_options/local_trip_options_repository.dart';
import 'package:rahhala_app/features/ai_recommendation/data/repositories/trip_options/remote_trip_options_repository.dart';
import 'package:rahhala_app/features/ai_recommendation/data/services/navigation_service_impl.dart';
import 'package:rahhala_app/features/ai_recommendation/data/services/route_polling_service_impl.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/ai_trip_cubit.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/navigation_service.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/route_polling_service.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/navigation/trip_navigation_cubit.dart';
import 'package:rahhala_app/features/ai_recommendation/domain/repositories/trip_options_repository.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/cubit/navigation_voice_cubit.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_location_tracking_service.dart';
import 'package:rahhala_app/features/ai_recommendation/presentation/widgets/trip_details/trip_navigation_voice_service.dart';

// ChatBot imports
import 'package:rahhala_app/features/chatbot/data/sources/chat_bot_api_service.dart';
import 'package:rahhala_app/features/chatbot/data/repositories/chat_bot_repository_impl.dart';
import 'package:rahhala_app/features/chatbot/domain/repositories/chat_bot_repository.dart';
import 'package:rahhala_app/features/chatbot/domain/usecases/send_message_usecase.dart';
import 'package:rahhala_app/features/chatbot/domain/usecases/stream_message_usecase.dart';
import 'package:rahhala_app/features/chatbot/domain/usecases/create_context_usecase.dart';
import 'package:rahhala_app/features/chatbot/domain/usecases/update_context_items_usecase.dart';
import 'package:rahhala_app/features/chatbot/domain/usecases/get_context_usecase.dart';
import 'package:rahhala_app/features/chatbot/domain/usecases/discard_context_usecase.dart';
import 'package:rahhala_app/features/chatbot/presentation/cubit/chat_bot_cubit.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  final firebaseObservabilityReady = await _initializeFirebaseObservability();

  final prefs = await SharedPreferences.getInstance();
  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );
  await _clearStaleKeychainOnFreshInstall(prefs, secureStorage);
  final tokenStorage = TokenStorage(
    secureStorage: secureStorage,
    legacyPrefs: prefs,
  );
  await tokenStorage.initialize();
  final localeController = AppLocaleController(preferences: prefs);
  sl.registerSingleton<AppLocaleController>(localeController);
  // Lets the data layer produce messages in the language the UI shows.
  AppMessages.localeResolver = () => localeController.locale;
  sl.registerLazySingleton<OnboardingRepository>(
    () => SharedPreferencesOnboardingRepository(preferences: prefs),
  );
  sl.registerSingleton<TokenStorage>(tokenStorage);
  sl.registerLazySingleton<UserSession>(() => UserSession());
  sl.registerLazySingleton<AuthSessionService>(
    () => AuthSessionService(
      tokenStorage: sl<TokenStorage>(),
      userSession: sl<UserSession>(),
    ),
  );
  sl.registerLazySingleton<AppBootstrapService>(
    () => AppBootstrapService(
      onboardingRepository: sl<OnboardingRepository>(),
      authSessionService: sl<AuthSessionService>(),
    ),
  );
  sl.registerFactory<AppBootstrapCubit>(
    () => AppBootstrapCubit(service: sl<AppBootstrapService>()),
  );
  sl.registerFactory<OnboardingCubit>(
    () => OnboardingCubit(repository: sl<OnboardingRepository>()),
  );
  sl.registerLazySingleton<ImagePickerService>(() => ImagePickerServiceImpl());
  sl.registerLazySingleton<AnalyticsService>(
    () => AppConstants.enableAnalytics && firebaseObservabilityReady
        ? FirebaseAnalyticsService()
        : const NoopAnalyticsService(),
  );
  sl.registerLazySingleton<CrashReportingService>(
    () => AppConstants.enableCrashReporting && firebaseObservabilityReady
        ? FirebaseCrashReportingService()
        : const NoopCrashReportingService(),
  );
  AppErrorReporter.configure(sl<CrashReportingService>());

  sl.registerLazySingleton<SessionManager>(
    () => SessionManager(authSessionService: sl<AuthSessionService>()),
  );

  // The main API client is configured once, here. DioConsumer and the
  // repositories that use Dio directly share this instance, so base URL,
  // timeouts and interceptors are identical for every request.
  final dio = createApiDio(
    baseUrl: AppConfig.apiBaseUrl,
    tokenProvider: () => sl<TokenStorage>().token,
    onSessionExpired: () => sl<SessionManager>().expireSession(),
  );
  sl.registerLazySingleton<Dio>(() => dio);
  sl.registerLazySingleton<ApiConsumer>(() => DioConsumer(dio: sl<Dio>()));

  // The chatbot backend is a separate service with its own base URL and no
  // bearer token.
  final chatBotDio = Dio(BaseOptions(
    baseUrl: AppConfig.chatBotBaseUrl,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
    connectTimeout: AppConfig.connectTimeout,
    receiveTimeout: AppConfig.receiveTimeout,
    responseType: ResponseType.json,
  ));
  chatBotDio.interceptors.add(RetryInterceptor(dio: chatBotDio));
  sl.registerLazySingleton<Dio>(instanceName: 'chatbot', () => chatBotDio);

  sl.registerLazySingleton<AuthRepo>(
      () => AuthRepoImpl(apiConsumer: sl<ApiConsumer>()));
  sl.registerLazySingleton<PostLoginSessionUseCase>(
    () => PostLoginSessionUseCase(
      authSessionService: sl<AuthSessionService>(),
      userRepo: sl<UserRepo>(),
    ),
  );
  sl.registerFactory<LoginCubit>(
    () => LoginCubit(
      authRepo: sl<AuthRepo>(),
      postLoginSessionUseCase: sl<PostLoginSessionUseCase>(),
    ),
  );
  sl.registerFactory<RegisterCubit>(
      () => RegisterCubit(authRepo: sl<AuthRepo>()));
  sl.registerFactory<ForgotPasswordCubit>(
      () => ForgotPasswordCubit(authRepo: sl<AuthRepo>()));
  sl.registerFactory<VerifyOtpCubit>(
      () => VerifyOtpCubit(authRepo: sl<AuthRepo>()));
  sl.registerFactory<ResetPasswordCubit>(
      () => ResetPasswordCubit(authRepo: sl<AuthRepo>()));

  sl.registerLazySingleton<UserRepo>(
      () => UserRepoImpl(api: sl<ApiConsumer>()));
  sl.registerFactory<ProfileCubit>(
    () => ProfileCubit(
      repo: sl<UserRepo>(),
      authSessionService: sl<AuthSessionService>(),
    ),
  );
  sl.registerLazySingleton<ProfilePhotoUploadUseCase>(
    () => ProfilePhotoUploadUseCase(
      repo: sl<UserRepo>(),
      authSessionService: sl<AuthSessionService>(),
    ),
  );
  sl.registerFactory<EditProfileCubit>(
    () => EditProfileCubit(
      repo: sl<UserRepo>(),
      profilePhotoUploadUseCase: sl<ProfilePhotoUploadUseCase>(),
      imagePickerService: sl<ImagePickerService>(),
      authSessionService: sl<AuthSessionService>(),
    ),
  );

  sl.registerLazySingleton<GeminiRepository>(
      () => GeminiRepositoryImpl(apiConsumer: sl<ApiConsumer>()));
  sl.registerLazySingleton<LocalTripOptionsRepository>(
    () => const LocalTripOptionsRepository(),
  );
  sl.registerLazySingleton<TripOptionsRepository>(
    () => RemoteTripOptionsRepository(
      api: sl<ApiConsumer>(),
      fallback: sl<LocalTripOptionsRepository>(),
    ),
  );
  sl.registerFactory<AiTripCubit>(
    () => AiTripCubit(
      tripOptionsRepository: sl<TripOptionsRepository>(),
    ),
  );
  sl.registerLazySingleton<NavigationVoiceCubit>(() => NavigationVoiceCubit());
  sl.registerFactory<TripLocationTrackingService>(
    () => TripLocationTrackingService(),
  );
  sl.registerFactory<TripNavigationVoiceService>(
    () => TripNavigationVoiceService(),
  );
  sl.registerFactory<NavigationService>(
    () => NavigationServiceImpl(
      api: sl<ApiConsumer>(),
      locationService: sl<TripLocationTrackingService>(),
      voiceService: sl<TripNavigationVoiceService>(),
    ),
  );
  sl.registerFactory<RoutePollingService>(() => RoutePollingServiceImpl());
  sl.registerFactory<TripNavigationCubit>(
    () => TripNavigationCubit(
      navigationService: sl<NavigationService>(),
      routePollingService: sl<RoutePollingService>(),
    ),
  );

  sl.registerLazySingleton<ImageSearchRepository>(
    () => ImageSearchRepositoryImpl(api: sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<ImageAcquisitionService>(
    () => ImageAcquisitionServiceImpl(
      imagePickerService: sl<ImagePickerService>(),
    ),
  );
  sl.registerFactory<ImageSearchCubit>(
    () => ImageSearchCubit(
      repository: sl<ImageSearchRepository>(),
      imageAcquisitionService: sl<ImageAcquisitionService>(),
    ),
  );

  // ChatBot registration
  sl.registerLazySingleton<ChatBotApiService>(
    () => ChatBotApiService(dio: sl<Dio>(instanceName: 'chatbot')),
  );
  sl.registerLazySingleton<ChatBotRepository>(
    () => ChatBotRepositoryImpl(
      apiService: sl<ChatBotApiService>(),
    ),
  );

  // ChatBot Use Cases
  sl.registerLazySingleton<SendMessageUseCase>(
    () => SendMessageUseCase(sl<ChatBotRepository>()),
  );
  sl.registerLazySingleton<StreamMessageUseCase>(
    () => StreamMessageUseCase(sl<ChatBotRepository>()),
  );
  sl.registerLazySingleton<CreateContextUseCase>(
    () => CreateContextUseCase(sl<ChatBotRepository>()),
  );
  sl.registerLazySingleton<UpdateContextItemsUseCase>(
    () => UpdateContextItemsUseCase(sl<ChatBotRepository>()),
  );
  sl.registerLazySingleton<GetContextUseCase>(
    () => GetContextUseCase(sl<ChatBotRepository>()),
  );
  sl.registerLazySingleton<DiscardContextUseCase>(
    () => DiscardContextUseCase(sl<ChatBotRepository>()),
  );
  sl.registerLazySingleton<TripStore>(
    () => FileTripStore(
      directory: getApplicationSupportDirectory,
      owner: _signedInAccount,
    ),
  );
  sl.registerLazySingleton<TripHistoryRepository>(
    () => TripHistoryRepositoryImpl(
      api: sl<ApiConsumer>(),
      plans: sl<GeminiRepository>(),
      store: sl<TripStore>(),
      owner: _signedInAccount,
    ),
  );
  sl.registerLazySingleton<TripCreationCubit>(
    () => TripCreationCubit(
      plans: sl<GeminiRepository>(),
      trips: sl<TripHistoryRepository>(),
    ),
  );
  sl.registerFactoryParam<TripPlanCubit, Trip, void>(
    (trip, _) => TripPlanCubit(
      trip: trip,
      repository: sl<TripHistoryRepository>(),
    ),
  );
  sl.registerFactory<TripHistoryCubit>(
    () => TripHistoryCubit(repository: sl<TripHistoryRepository>()),
  );

  // ChatBot Cubit
  sl.registerLazySingleton<ChatBotCubit>(
    () => ChatBotCubit(
      sendMessageUseCase: sl<SendMessageUseCase>(),
      streamMessageUseCase: sl<StreamMessageUseCase>(),
      createContextUseCase: sl<CreateContextUseCase>(),
      updateContextItemsUseCase: sl<UpdateContextItemsUseCase>(),
      getContextUseCase: sl<GetContextUseCase>(),
      discardContextUseCase: sl<DiscardContextUseCase>(),
    ),
  );
  sl.registerLazySingleton<HomeRemoteDataSource>(
    () => HomeRemoteDataSourceImpl(
      api: sl(),
    ),
  );
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(remoteDataSource: sl<HomeRemoteDataSource>()),
  );

//details
  sl.registerFactory<PlaceDetailsCubit>(
    () => PlaceDetailsCubit(sl<HomeRepository>()),
  );

  sl.registerFactory<ReviewCubit>(
    () => ReviewCubit(sl<HomeRepository>()),
  );

  // App theme controller
  sl.registerSingleton<AppThemeController>(AppThemeController());

  sl.registerFactory<FavouritesCubit>(
    () => FavouritesCubit(sl<HomeRepository>()),
  );

  sl.registerLazySingleton<NearbyRemoteDataSource>(
    () => NearbyRemoteDataSourceImpl(api: sl<ApiConsumer>()),
  );
  sl.registerLazySingleton<NearbyRepository>(
    () => NearbyRepositoryImpl(remoteDataSource: sl<NearbyRemoteDataSource>()),
  );
  sl.registerLazySingleton<LocationService>(() => GeolocatorLocationService());
  sl.registerFactory<NearbyCubit>(
    () => NearbyCubit(
      repository: sl<NearbyRepository>(),
      locationService: sl<LocationService>(),
    ),
  );

  _registerSessionResetCallbacks();
}

/// Names the account that is signed in, or null for a guest.
String? _signedInAccount() {
  final session = sl<AuthSessionService>();
  return session.hasToken ? session.email ?? session.username : null;
}

const String _installMarkerKey = 'install_marker_v1';

/// The iOS Keychain survives uninstalling the app, but SharedPreferences
/// doesn't. Without this, a reinstalled app would start with the previous
/// owner's token. The marker lives in SharedPreferences, so it's missing
/// exactly on a fresh install.
///
/// Existing installs (onboarding already completed) keep their session when
/// they upgrade to this version.
Future<void> _clearStaleKeychainOnFreshInstall(
  SharedPreferences prefs,
  FlutterSecureStorage secureStorage,
) async {
  if (prefs.getBool(_installMarkerKey) ?? false) return;

  final isUpgrade = prefs.getBool('onboarding_done') ?? false;
  if (!isUpgrade) {
    try {
      await secureStorage.deleteAll();
    } catch (e, stackTrace) {
      AppLogger.instance.w(
        'Could not clear stale secure storage on fresh install',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }
  await prefs.setBool(_installMarkerKey, true);
}

/// User-scoped state that must not survive logout, account deletion or
/// session expiry.
void _registerSessionResetCallbacks() {
  sl<SessionManager>()
    ..registerAccountDeletedCallback(() => sl<TripStore>().deleteAll())
    ..registerResetCallback(() => sl<TripCreationCubit>().reset())
    ..registerResetCallback(() => sl<ChatBotCubit>().clearConversation())
    ..registerResetCallback(() => PaintingBinding.instance.imageCache.clear())
    ..registerResetCallback(() => sl<AnalyticsService>().setUser(null));
}

/// Builds the configured [Dio] for the main Rahhala API.
@visibleForTesting
Dio createApiDio({
  required String baseUrl,
  required String? Function() tokenProvider,
  required void Function() onSessionExpired,
}) {
  final dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: AppConfig.connectTimeout,
    receiveTimeout: AppConfig.receiveTimeout,
    sendTimeout: AppConfig.sendTimeout,
    responseType: ResponseType.json,
    validateStatus: (code) => code != null && code < 400,
    headers: const {'Accept': 'application/json'},
  ));
  dio.interceptors.addAll([
    ApiInterceptors(tokenProvider: tokenProvider),
    UnauthorizedInterceptor(onSessionExpired: onSessionExpired),
    RetryInterceptor(dio: dio),
    if (kDebugMode)
      LogInterceptor(
        requestHeader: false,
        responseHeader: false,
        requestBody: false,
        responseBody: false,
        logPrint: (line) => AppLogger.instance.d(line),
      ),
  ]);
  return dio;
}

Future<bool> _initializeFirebaseObservability() async {
  if (!AppConstants.enableAnalytics && !AppConstants.enableCrashReporting) {
    return false;
  }

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    return true;
  } catch (e, stackTrace) {
    AppLogger.instance.w(
      'Firebase observability disabled because initialization failed',
      error: e,
      stackTrace: stackTrace,
    );
    return false;
  }
}
