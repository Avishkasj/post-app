import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/restore_session_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/posts/data/datasources/posts_remote_data_source.dart';
import '../../features/posts/data/repositories/posts_repository_impl.dart';
import '../../features/posts/domain/repositories/posts_repository.dart';
import '../../features/posts/domain/usecases/get_post_detail_usecase.dart';
import '../../features/posts/domain/usecases/get_posts_usecase.dart';
import '../../features/posts/domain/usecases/search_posts_usecase.dart';
import '../../features/posts/presentation/bloc/post_detail/post_detail_bloc.dart';
import '../../features/posts/presentation/bloc/posts_bloc.dart';
import '../config/app_config.dart';
import '../network/dio_client.dart';
import '../storage/local_storage.dart';

/// The app's single composition root.
///
/// [sl] ("service locator") is a thin registry, not a hidden dependency:
/// every class registered here still receives its own dependencies through
/// its constructor (see each `registerLazySingleton`/`registerFactory`
/// call below). `get_it` is only ever referenced from here and from
/// `main.dart`/tests - feature code never imports it, which is what keeps
/// the graph swappable for tests (see test/helpers for how mocks are
/// substituted in isolation, without touching this file).
final GetIt sl = GetIt.instance;

Future<void> setupDependencies() async {
  // ---- External / core ----------------------------------------------
  final sharedPreferences = await SharedPreferences.getInstance();
  sl
    ..registerLazySingleton<SharedPreferences>(() => sharedPreferences)
    ..registerLazySingleton<LocalStorage>(() => SharedPreferencesStorage(sl()));

  // Registered before DioClient so DioClient's token provider can close
  // over it without either one depending on the other's *type*.
  sl.registerLazySingleton<AuthLocalDataSource>(() => AuthLocalDataSourceImpl(sl()));

  sl.registerLazySingleton<DioClient>(
    () => DioClient(tokenProvider: () => sl<AuthLocalDataSource>().getAccessToken()),
  );

  // ---- Auth feature ----------------------------------------------------
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(sl()))
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
    )
    ..registerLazySingleton(() => LoginUseCase(sl()))
    ..registerLazySingleton(() => RestoreSessionUseCase(sl()))
    ..registerLazySingleton(() => LogoutUseCase(sl()))
    ..registerLazySingleton(
      () => AuthBloc(
        loginUseCase: sl(),
        restoreSessionUseCase: sl(),
        logoutUseCase: sl(),
      ),
    );

  // ---- Posts feature -----------------------------------------------------
  sl
    ..registerLazySingleton<PostsRemoteDataSource>(() => PostsRemoteDataSourceImpl(sl()))
    ..registerLazySingleton<PostsRepository>(() => PostsRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetPostsUseCase(sl()))
    ..registerLazySingleton(() => SearchPostsUseCase(sl()))
    ..registerLazySingleton(() => GetPostDetailUseCase(sl()))
    ..registerFactory(
      () => PostsBloc(
        getPostsUseCase: sl(),
        searchPostsUseCase: sl(),
        paginationLimit: AppConfig.paginationLimit,
        searchDebounceMs: AppConfig.searchDebounceMs,
      ),
    )
    ..registerFactory(() => PostDetailBloc(getPostDetailUseCase: sl()));
}
