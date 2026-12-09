import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:naseh_digital/core/services/media_picker_service.dart';
import 'package:naseh_digital/core/services/voice_recorder_service.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/consultations/data/datasources/consultation_remote_datasource.dart';
import 'package:naseh_digital/features/consultations/data/repositories/consultation_repository_impl.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/domain/repositories/consultation_repository.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/create_consultation_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/get_categories_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/get_consultation_replies_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/get_user_consultations_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/mark_replies_read_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/send_chat_reply_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/submit_review_usecase.dart';
import 'package:naseh_digital/features/consultations/domain/usecases/toggle_favorite_usecase.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/ask_consultation_cubit.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chat_details_cubit.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chats_list_cubit.dart';
import 'package:naseh_digital/features/home/data/datasources/home_remote_datasource.dart';
import 'package:naseh_digital/features/home/data/repositories/home_repository_impl.dart';
import 'package:naseh_digital/features/home/domain/repositories/home_repository.dart';
import 'package:naseh_digital/features/home/domain/repositories/last_seen_notification_store.dart';
import 'package:naseh_digital/features/home/domain/usecases/fetch_home_dashboard_usecase.dart';
import 'package:naseh_digital/features/home/presentation/cubits/home_cubit.dart';
import 'package:naseh_digital/core/error/failure_mapper.dart';
import 'package:naseh_digital/core/network/api_client.dart';
import 'package:naseh_digital/core/network/app_config.dart';
import 'package:naseh_digital/core/network/dio_api_client.dart';
import 'package:naseh_digital/core/network/dio_factory.dart';
import 'package:naseh_digital/core/network/interceptors/auth_header_interceptor.dart';
import 'package:naseh_digital/core/network/interceptors/connectivity_interceptor.dart';
import 'package:naseh_digital/core/network/interceptors/logging_interceptor.dart';
import 'package:naseh_digital/core/network/network_info.dart';
import 'package:naseh_digital/core/services/device_info_service.dart';
import 'package:naseh_digital/core/services/location_lookup_service.dart';
import 'package:naseh_digital/core/services/push_notification_service.dart';
import 'package:naseh_digital/core/services/url_launcher_service.dart';
import 'package:hive/hive.dart';
import 'package:naseh_digital/features/account/data/repositories/account_repository_impl.dart';
import 'package:naseh_digital/features/account/domain/repositories/account_repository.dart';
import 'package:naseh_digital/features/account/domain/usecases/change_password_usecase.dart';
import 'package:naseh_digital/features/account/domain/usecases/update_personal_data_usecase.dart';
import 'package:naseh_digital/features/account/domain/usecases/update_project_data_usecase.dart';
import 'package:naseh_digital/features/account/presentation/cubits/change_password_cubit.dart';
import 'package:naseh_digital/features/account/presentation/cubits/personal_data_cubit.dart';
import 'package:naseh_digital/features/account/presentation/cubits/project_data_cubit.dart';
import 'package:naseh_digital/features/auth/domain/entities/project_info.dart';
import 'package:naseh_digital/features/evaluation/data/repositories/evaluation_repository_impl.dart';
import 'package:naseh_digital/features/evaluation/data/repositories/hive_evaluation_draft_store.dart';
import 'package:naseh_digital/features/evaluation/domain/repositories/evaluation_repository.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/get_evaluation_results_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/load_evaluation_questions_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/save_draft_answer_usecase.dart';
import 'package:naseh_digital/features/evaluation/domain/usecases/submit_evaluation_usecase.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';
import 'package:naseh_digital/features/home/data/repositories/storage_last_seen_notification_store.dart';
import 'package:naseh_digital/features/more/data/repositories/contact_repository_impl.dart';
import 'package:naseh_digital/features/more/domain/repositories/contact_repository.dart';
import 'package:naseh_digital/features/more/domain/usecases/send_contact_message_usecase.dart';
import 'package:naseh_digital/features/more/presentation/cubits/contact_cubit.dart';
import 'package:naseh_digital/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:naseh_digital/features/notifications/domain/repositories/notification_repository.dart';
import 'package:naseh_digital/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:naseh_digital/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:naseh_digital/core/storage/local_storage.dart';
import 'package:naseh_digital/core/storage/secure_storage.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:naseh_digital/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:naseh_digital/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:naseh_digital/features/auth/data/strategies/google_auth_strategy.dart';
import 'package:naseh_digital/features/auth/domain/repositories/auth_repository.dart';
import 'package:naseh_digital/features/auth/domain/usecases/check_email_availability_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/login_user_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/login_with_strategy_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/logout_user_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/register_user_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/send_verification_code_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/set_new_password_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/verify_email_usecase.dart';
import 'package:naseh_digital/features/auth/domain/usecases/verify_reset_code_usecase.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/login_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/reset_password_cubit.dart';

/// Global service locator.
final GetIt sl = GetIt.instance;

Future<void> configureDependencies({
  required AppConfig config,
  required LocalStorage localStorage,
}) async {
  _registerCore(config, localStorage);
  _registerServices();
  _registerAuthFeature();
  _registerConsultationsFeature();
  _registerHomeFeature();
  _registerNotificationsFeature();
  _registerAccountFeature();
  _registerEvaluationFeature();
  _registerMoreFeature();
}

void _registerCore(AppConfig config, LocalStorage localStorage) {
  sl
    ..registerSingleton<AppConfig>(config)
    ..registerSingleton<LocalStorage>(localStorage)
    ..registerLazySingleton<SecureStorage>(
      () => FlutterSecureStorageAdapter(const FlutterSecureStorage()),
    )
    ..registerLazySingleton<SessionManager>(
      () => SessionManager(sl<LocalStorage>()),
    )
    ..registerLazySingleton<NetworkInfo>(
      () => ConnectivityNetworkInfo(Connectivity()),
    )
    ..registerLazySingleton<FailureMapper>(() => const FailureMapper())
    ..registerLazySingleton<Dio>(_createDio)
    ..registerLazySingleton<ApiClient>(() => DioApiClient(sl<Dio>()));
}

Dio _createDio() {
  return DioFactory.create(
    config: sl<AppConfig>(),
    interceptors: [
      ConnectivityInterceptor(sl<NetworkInfo>()),
      AuthHeaderInterceptor(),
      LoggingInterceptor(),
    ],
  );
}

void _registerServices() {
  sl
    ..registerLazySingleton<DeviceInfoService>(
      () => DeviceInfoPlusService(DeviceInfoPlugin()),
    )
    ..registerLazySingleton<PushNotificationService>(
      () => FirebasePushNotificationService(FirebaseMessaging.instance),
    )
    ..registerLazySingleton<UrlLauncherService>(
      () => const DefaultUrlLauncherService(),
    )
    ..registerLazySingleton<MediaPickerService>(
      () => ImagePickerMediaService(ImagePicker()),
    )
    ..registerFactory<VoiceRecorderService>(
      () => RecordVoiceRecorderService(),
    )
    ..registerLazySingleton<ToastService>(() => const FluttertoastService())
    ..registerLazySingleton<LocationLookupService>(
      () => const LocationLookupService(),
    );
}

void _registerAuthFeature() {
  _registerAuthData();
  _registerAuthUseCases();
  _registerAuthCubits();
}

void _registerAuthData() {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<FirebaseAuthDataSource>(
      () => FirebaseAuthDataSource(FirebaseAuth.instance),
    )
    ..registerLazySingleton<GoogleAuthStrategy>(
      () => GoogleAuthStrategy(sl<AppConfig>()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remote: sl<AuthRemoteDataSource>(),
        firebaseAuth: sl<FirebaseAuthDataSource>(),
        deviceInfo: sl<DeviceInfoService>(),
        pushNotifications: sl<PushNotificationService>(),
        config: sl<AppConfig>(),
        failureMapper: sl<FailureMapper>(),
      ),
    );
}

void _registerAuthUseCases() {
  sl
    ..registerLazySingleton(
      () => LoginUserUseCase(sl<AuthRepository>(), sl<SessionManager>()),
    )
    ..registerLazySingleton(() => LoginWithStrategyUseCase(sl()))
    ..registerLazySingleton(() => CheckEmailAvailabilityUseCase(sl()))
    ..registerLazySingleton(() => VerifyEmailUseCase(sl()))
    ..registerLazySingleton(
      () => RegisterUserUseCase(sl<AuthRepository>(), sl<SessionManager>()),
    )
    ..registerLazySingleton(() => SendVerificationCodeUseCase(sl()))
    ..registerLazySingleton(() => VerifyResetCodeUseCase(sl()))
    ..registerLazySingleton(() => SetNewPasswordUseCase(sl()))
    ..registerLazySingleton(() => LogoutUserUseCase(sl()));
}

void _registerAuthCubits() {
  sl
    ..registerFactory(
      () => LoginCubit(loginWithStrategy: sl(), googleStrategy: sl()),
    )
    ..registerFactory(
      () => RegisterCubit(
        checkEmailAvailability: sl(),
        verifyEmail: sl(),
        registerUser: sl(),
        googleStrategy: sl(),
        lookup: sl(),
      ),
    )
    ..registerFactory(
      () => ResetPasswordCubit(
        sendVerificationCode: sl(),
        verifyResetCode: sl(),
        setNewPassword: sl(),
      ),
    );
}

void _registerConsultationsFeature() {
  sl
    ..registerLazySingleton<ConsultationRemoteDataSource>(
      () => ConsultationRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<ConsultationRepository>(
      () => ConsultationRepositoryImpl(
        remote: sl<ConsultationRemoteDataSource>(),
        failureMapper: sl<FailureMapper>(),
      ),
    );
  _registerConsultationUseCases();
  _registerConsultationCubits();
}

void _registerConsultationUseCases() {
  sl
    ..registerLazySingleton(() => GetCategoriesUseCase(sl()))
    ..registerLazySingleton(
      () => GetUserConsultationsUseCase(
        sl<ConsultationRepository>(),
        sl<SessionManager>(),
      ),
    )
    ..registerLazySingleton(() => GetConsultationRepliesUseCase(sl()))
    ..registerLazySingleton(() => MarkRepliesReadUseCase(sl()))
    ..registerLazySingleton(
      () => SendChatReplyUseCase(
        sl<ConsultationRepository>(),
        sl<SessionManager>(),
      ),
    )
    ..registerLazySingleton(
      () => ToggleFavoriteUseCase(
        sl<ConsultationRepository>(),
        sl<SessionManager>(),
      ),
    )
    ..registerLazySingleton(
      () => SubmitReviewUseCase(
        sl<ConsultationRepository>(),
        sl<SessionManager>(),
      ),
    )
    ..registerLazySingleton(
      () => CreateConsultationUseCase(
        sl<ConsultationRepository>(),
        sl<SessionManager>(),
      ),
    );
}

void _registerConsultationCubits() {
  sl
    ..registerFactory(() => ChatsListCubit(getConsultations: sl()))
    ..registerFactoryParam<ChatDetailsCubit, Consultation, void>(
      (consultation, _) => ChatDetailsCubit(
        consultation: consultation,
        getReplies: sl(),
        markRead: sl(),
        sendReply: sl(),
        toggleFavorite: sl(),
        submitReview: sl(),
        mediaPicker: sl(),
      ),
    )
    ..registerFactoryParam<AskConsultationCubit, Category, Consultant?>(
      (category, consultant) => AskConsultationCubit(
        category: category,
        consultant: consultant,
        createConsultation: sl(),
        mediaPicker: sl(),
      ),
    );
}

void _registerHomeFeature() {
  sl
    ..registerLazySingleton<LastSeenNotificationStore>(
      () => StorageLastSeenNotificationStore(sl<LocalStorage>()),
    )
    ..registerLazySingleton<HomeRemoteDataSource>(
      () => HomeRemoteDataSourceImpl(sl<ApiClient>()),
    )
    ..registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(
        remote: sl<HomeRemoteDataSource>(),
        deviceInfo: sl<DeviceInfoService>(),
        pushNotifications: sl<PushNotificationService>(),
        config: sl<AppConfig>(),
        failureMapper: sl<FailureMapper>(),
      ),
    )
    ..registerLazySingleton(
      () => FetchHomeDashboardUseCase(
        sl<HomeRepository>(),
        sl<SessionManager>(),
      ),
    )
    ..registerFactory(
      () => HomeCubit(
        fetchDashboard: sl(),
        session: sl<SessionManager>(),
        lastSeenNotification: sl(),
      ),
    );
}
void _registerNotificationsFeature() {
  sl
    ..registerLazySingleton<NotificationRepository>(
      () => NotificationRepositoryImpl(
        sl<ApiClient>(),
        failureMapper: sl<FailureMapper>(),
      ),
    )
    ..registerLazySingleton(
      () => GetNotificationsUseCase(
        sl<NotificationRepository>(),
        sl<SessionManager>(),
        sl<LastSeenNotificationStore>(),
      ),
    )
    ..registerFactory(() => NotificationsCubit(getNotifications: sl()));
}

void _registerAccountFeature() {
  sl
    ..registerLazySingleton<AccountRepository>(
      () => AccountRepositoryImpl(
        sl<ApiClient>(),
        failureMapper: sl<FailureMapper>(),
      ),
    )
    ..registerLazySingleton(
      () => UpdatePersonalDataUseCase(
        sl<AccountRepository>(),
        sl<SessionManager>(),
      ),
    )
    ..registerLazySingleton(
      () => UpdateProjectDataUseCase(
        sl<AccountRepository>(),
        sl<SessionManager>(),
      ),
    )
    ..registerLazySingleton(
      () => ChangePasswordUseCase(
        sl<AccountRepository>(),
        sl<SessionManager>(),
      ),
    )
    ..registerFactory(() => PersonalDataCubit(updatePersonalData: sl()))
    ..registerFactory(() => ChangePasswordCubit(changePassword: sl()))
    ..registerFactory(
      () => ProjectDataCubit(
        current:
            sl<SessionManager>().currentUser?.project ?? const ProjectInfo(),
        updateProject: sl(),
        lookup: sl(),
      ),
    );
}

void _registerEvaluationFeature() {
  sl
    ..registerLazySingleton<EvaluationRepository>(
      () => EvaluationRepositoryImpl(
        sl<ApiClient>(),
        failureMapper: sl<FailureMapper>(),
      ),
    )
    ..registerLazySingleton<EvaluationDraftStore>(
      () => HiveEvaluationDraftStore(Hive.box(StorageBoxes.evaluation)),
    )
    ..registerLazySingleton(
      () => LoadEvaluationQuestionsUseCase(
        sl<EvaluationRepository>(),
        sl<EvaluationDraftStore>(),
      ),
    )
    ..registerLazySingleton(() => SaveDraftAnswerUseCase(sl()))
    ..registerLazySingleton(
      () => SubmitEvaluationUseCase(
        sl<EvaluationRepository>(),
        sl<EvaluationDraftStore>(),
        sl<SessionManager>(),
      ),
    )
    ..registerLazySingleton(
      () => GetEvaluationResultsUseCase(
        sl<EvaluationRepository>(),
        sl<SessionManager>(),
      ),
    )
    ..registerFactory(
      () => EvaluationCubit(
        loadQuestions: sl(),
        saveDraft: sl(),
        submitEvaluation: sl(),
        getResults: sl(),
      ),
    );
}

void _registerMoreFeature() {
  sl
    ..registerLazySingleton<ContactRepository>(
      () => ContactRepositoryImpl(
        sl<ApiClient>(),
        failureMapper: sl<FailureMapper>(),
      ),
    )
    ..registerLazySingleton(
      () => SendContactMessageUseCase(
        sl<ContactRepository>(),
        sl<SessionManager>(),
      ),
    )
    ..registerFactory(() => ContactCubit(sendMessage: sl()));
}
