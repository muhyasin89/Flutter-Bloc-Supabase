import 'package:dartz/dartz.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/features/inventory/domain/entity/inventory_entity.dart';

abstract class InventoryRepository {
  Stream<List<InventoryEntity>> watchInventoryItems();

  Future<Either<Failure, List<InventoryEntity>>> getInventoryItems();

  Future<Either<Failure, InventoryEntity>> getInventoryById(String id);

  Future<Either<Failure, InventoryEntity>> createInventory({
    required int productId,
    required int warehouseId,
    String? qualityOnHand,
    String? qualityReserve,
    String? reorderLevel,
  });

  Future<Either<Failure, InventoryEntity>> updateInventory({
    required String id,
    required int productId,
    required int warehouseId,
    String? qualityOnHand,
    String? qualityReserve,
    String? reorderLevel,
  });

  Future<Either<Failure, void>> deleteInventory(String id);
}
