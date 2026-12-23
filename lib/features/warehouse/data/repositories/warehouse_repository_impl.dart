import 'package:dartz/dartz.dart';
import 'package:pacak/core/data/repository_guard.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/features/warehouse/data/datasources/warehouse_remote_datasource.dart';
import 'package:pacak/features/warehouse/domain/entity/warehouse_entity.dart';
import 'package:pacak/features/warehouse/domain/repository/warehouse_repository.dart';

class WarehouseRepositoryImpl implements WarehouseRepository {
  final WarehouseRemoteDatasource remoteDataSource;

  WarehouseRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<WarehouseEntity>>> getWarehouses() {
    return guardServerCall(() => remoteDataSource.getWarehouses());
  }

  @override
  Future<Either<Failure, WarehouseEntity>> getWarehouseById(String id) {
    return guardServerCall(() => remoteDataSource.getWarehouseById(id));
  }

  @override
  Future<Either<Failure, WarehouseEntity>> createWarehouse({
    required String name,
    WarehouseLocation? location,
    required bool isActive,
  }) {
    final now = DateTime.now().toUtc().toIso8601String();
    return guardServerCall(
      () => remoteDataSource.createWarehouse({
        'name': name,
        'location': location?.toJson(),
        'is_active': isActive,
        'created_at': now,
        'updated_at': now,
        'user_id': remoteDataSource.currentUserId,
      }),
    );
  }

  @override
  Future<Either<Failure, WarehouseEntity>> updateWarehouse({
    required String id,
    required String name,
    WarehouseLocation? location,
    required bool isActive,
  }) {
    return guardServerCall(
      () => remoteDataSource.updateWarehouse(id, {
        'name': name,
        'location': location?.toJson(),
        'is_active': isActive,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }),
    );
  }

  @override
  Future<Either<Failure, void>> deleteWarehouse(String id) {
    return guardServerCall(() => remoteDataSource.deleteWarehouse(id));
  }
}
