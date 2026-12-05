import 'package:get_it/get_it.dart';
import 'package:pacak/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:pacak/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:pacak/features/auth/domain/repository/auth_repository.dart';
import 'package:pacak/features/auth/domain/usecases/check_auth_usease.dart';
import 'package:pacak/features/auth/domain/usecases/get_current_usecase.dart';
import 'package:pacak/features/auth/domain/usecases/login_usecase.dart';
import 'package:pacak/features/auth/domain/usecases/logout_usecase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/auth/data/datasources/auth_local_datasources.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  sl.registerFactory(
    () => AuthBloc(
      loginUsecase: sl(),
      logoutUsecase: sl(),
      getCurrentUsecase: sl(),
      checkAuthUsecase: sl(),
    ),
  );

  sl.registerLazySingleton(() => LoginUsecase(repository: sl()));
  sl.registerLazySingleton(() => LogoutUsecase(repository: sl()));
  sl.registerLazySingleton(() => GetCurrentUsecase(repository: sl()));
  sl.registerLazySingleton(() => CheckAuthUsecase(repository: sl()));

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      authRemoteDataSource: sl(),
      authLocalDataSource: sl(),
    ),
  );

  sl.registerLazySingleton<AuthRemoteDatasource>(
    () => AuthRemoteDataSourceImpl(supabaseClient: sl()),
  );
  sl.registerLazySingleton<AuthLocalDatasources>(
    () => AuthLocalDataSourceImpl(sharedPreferences: sl()),
  );

  sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);

  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
}
