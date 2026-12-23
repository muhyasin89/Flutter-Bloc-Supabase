import 'package:dartz/dartz.dart';
import 'package:pacak/core/data/repository_guard.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/features/inventory/data/datasources/inventory_remote_datasource.dart';
import 'package:pacak/features/inventory/domain/entity/inventory_entity.dart';
import 'package:pacak/features/inventory/domain/repository/inventory_repository.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryRemoteDatasource remoteDataSource;

  InventoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<InventoryEntity>>> getInventoryItems() {
    return guardServerCall(() => remoteDataSource.getInventoryItems());
  }

  @override
  Future<Either<Failure, InventoryEntity>> getInventoryById(String id) {
    return guardServerCall(() => remoteDataSource.getInventoryById(id));
  }

  @override
  Future<Either<Failure, InventoryEntity>> createInventory({
    required int productId,
    required int warehouseId,
    String? qualityOnHand,
    String? qualityReserve,
    String? reorderLevel,
  }) {
    final now = DateTime.now().toUtc().toIso8601String();
    return guardServerCall(
      () => remoteDataSource.createInventory({
        'product_id': productId,
        'warehouse_id': warehouseId,
        'quality_on_hand': qualityOnHand,
        'quality_reserve': qualityReserve,
        'reorder_level': reorderLevel,
        'created_at': now,
        'updated_at': now,
        'user_id': remoteDataSource.currentUserId,
      }),
    );
  }

  @override
  Future<Either<Failure, InventoryEntity>> updateInventory({
    required String id,
    required int productId,
    required int warehouseId,
    String? qualityOnHand,
    String? qualityReserve,
    String? reorderLevel,
  }) {
    return guardServerCall(
      () => remoteDataSource.updateInventory(id, {
        'product_id': productId,
        'warehouse_id': warehouseId,
        'quality_on_hand': qualityOnHand,
        'quality_reserve': qualityReserve,
        'reorder_level': reorderLevel,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }),
    );
  }

  @override
  Future<Either<Failure, void>> deleteInventory(String id) {
    return guardServerCall(() => remoteDataSource.deleteInventory(id));
  }
}
