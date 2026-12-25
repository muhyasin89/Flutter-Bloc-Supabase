import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:pacak/core/database/app_database.dart';
import 'package:pacak/features/auth/data/datasources/auth_local_datasources.dart';
import 'package:pacak/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:pacak/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:pacak/features/auth/domain/repository/auth_repository.dart';
import 'package:pacak/features/auth/domain/usecases/check_auth_usease.dart';
import 'package:pacak/features/auth/domain/usecases/get_current_usecase.dart';
import 'package:pacak/features/auth/domain/usecases/google_login_usecase.dart';
import 'package:pacak/features/auth/domain/usecases/login_usecase.dart';
import 'package:pacak/features/auth/domain/usecases/logout_usecase.dart';
import 'package:pacak/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:pacak/features/category/data/datasources/category_remote_datasource.dart';
import 'package:pacak/features/category/data/repositories/category_repository_impl.dart';
import 'package:pacak/features/category/domain/repository/category_repository.dart';
import 'package:pacak/features/category/domain/usecase/category_usecase.dart';
import 'package:pacak/features/category/presentation/bloc/category_bloc.dart';
import 'package:pacak/features/inventory/data/datasources/inventory_remote_datasource.dart';
import 'package:pacak/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:pacak/features/inventory/domain/repository/inventory_repository.dart';
import 'package:pacak/features/inventory/domain/usecase/inventory_usecase.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_bloc.dart';
import 'package:pacak/features/product/data/datasources/product_remote_datasource.dart';
import 'package:pacak/features/product/data/repositories/product_repository_impl.dart';
import 'package:pacak/features/product/domain/repository/product_repository.dart';
import 'package:pacak/features/product/domain/usecase/product_usecase.dart';
import 'package:pacak/features/product/presentation/bloc/product_bloc.dart';
import 'package:pacak/features/sync/data/sync_engine.dart';
import 'package:pacak/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:pacak/features/warehouse/data/datasources/warehouse_remote_datasource.dart';
import 'package:pacak/features/warehouse/data/repositories/warehouse_repository_impl.dart';
import 'package:pacak/features/warehouse/domain/repository/warehouse_repository.dart';
import 'package:pacak/features/warehouse/domain/usecase/warehouse_usecase.dart';
import 'package:pacak/features/warehouse/presentation/bloc/warehouse_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Auth
  sl.registerFactory(
    () => AuthBloc(
      loginUsecase: sl(),
      googleLoginUsecase: sl(),
      logoutUsecase: sl(),
      getCurrentUsecase: sl(),
      checkAuthUsecase: sl(),
    ),
  );
  sl.registerLazySingleton(() => LoginUsecase(repository: sl()));
  sl.registerLazySingleton(() => GoogleLoginUsecase(repository: sl()));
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
    () => AuthRemoteDataSourceImpl(
      supabaseClient: sl(),
      googleSignIn: sl(),
    ),
  );
  sl.registerLazySingleton<AuthLocalDatasources>(
    () => AuthLocalDataSourceImpl(sharedPreferences: sl()),
  );

  // Category
  sl.registerFactory(
    () => CategoryBloc(
      getCategoriesUsecase: sl(),
      createCategoryUsecase: sl(),
      updateCategoryUsecase: sl(),
      deleteCategoryUsecase: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetCategoriesUsecase(repository: sl()));
  sl.registerLazySingleton(() => GetCategoryByIdUsecase(repository: sl()));
  sl.registerLazySingleton(() => CreateCategoryUsecase(repository: sl()));
  sl.registerLazySingleton(() => UpdateCategoryUsecase(repository: sl()));
  sl.registerLazySingleton(() => DeleteCategoryUsecase(repository: sl()));
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<CategoryRemoteDatasource>(
    () => CategoryRemoteDataSourceImpl(supabaseClient: sl()),
  );

  // Product
  sl.registerFactory(
    () => ProductBloc(
      getProductsUsecase: sl(),
      createProductUsecase: sl(),
      updateProductUsecase: sl(),
      deleteProductUsecase: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetProductsUsecase(repository: sl()));
  sl.registerLazySingleton(() => GetProductByIdUsecase(repository: sl()));
  sl.registerLazySingleton(() => CreateProductUsecase(repository: sl()));
  sl.registerLazySingleton(() => UpdateProductUsecase(repository: sl()));
  sl.registerLazySingleton(() => DeleteProductUsecase(repository: sl()));
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ProductRemoteDatasource>(
    () => ProductRemoteDataSourceImpl(supabaseClient: sl()),
  );

  // Inventory (Offline-First Transactional Outbox)
  sl.registerFactory(
    () => InventoryBloc(
      watchInventoryItemsUsecase: sl(),
      createInventoryUsecase: sl(),
      updateInventoryUsecase: sl(),
      deleteInventoryUsecase: sl(),
    ),
  );
  sl.registerLazySingleton(() => WatchInventoryItemsUsecase(repository: sl()));
  sl.registerLazySingleton(() => GetInventoryItemsUsecase(repository: sl()));
  sl.registerLazySingleton(() => GetInventoryByIdUsecase(repository: sl()));
  sl.registerLazySingleton(() => CreateInventoryUsecase(repository: sl()));
  sl.registerLazySingleton(() => UpdateInventoryUsecase(repository: sl()));
  sl.registerLazySingleton(() => DeleteInventoryUsecase(repository: sl()));
  sl.registerLazySingleton<InventoryRepository>(
    () => InventoryRepositoryImpl(
      database: sl(),
      remoteDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<InventoryRemoteDatasource>(
    () => InventoryRemoteDataSourceImpl(supabaseClient: sl()),
  );

  // Sync Engine
  sl.registerLazySingleton(
    () => SyncEngine(
      database: sl(),
      remoteDataSource: sl(),
    ),
  );
  sl.registerFactory(
    () => SyncBloc(
      syncEngine: sl(),
      connectivity: sl(),
    ),
  );

  // Warehouse
  sl.registerFactory(
    () => WarehouseBloc(
      getWarehousesUsecase: sl(),
      createWarehouseUsecase: sl(),
      updateWarehouseUsecase: sl(),
      deleteWarehouseUsecase: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetWarehousesUsecase(repository: sl()));
  sl.registerLazySingleton(() => GetWarehouseByIdUsecase(repository: sl()));
  sl.registerLazySingleton(() => CreateWarehouseUsecase(repository: sl()));
  sl.registerLazySingleton(() => UpdateWarehouseUsecase(repository: sl()));
  sl.registerLazySingleton(() => DeleteWarehouseUsecase(repository: sl()));
  sl.registerLazySingleton<WarehouseRepository>(
    () => WarehouseRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<WarehouseRemoteDatasource>(
    () => WarehouseRemoteDataSourceImpl(supabaseClient: sl()),
  );

  // External & Database
  sl.registerLazySingleton<AppDatabase>(AppDatabase.defaults);
  sl.registerLazySingleton<Connectivity>(Connectivity.new);
  sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn.instance);
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
}
