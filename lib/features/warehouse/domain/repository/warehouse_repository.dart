import 'package:dartz/dartz.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/features/warehouse/domain/entity/warehouse_entity.dart';

abstract class WarehouseRepository {
  Future<Either<Failure, List<WarehouseEntity>>> getWarehouses();

  Future<Either<Failure, WarehouseEntity>> getWarehouseById(String id);

  Future<Either<Failure, WarehouseEntity>> createWarehouse({
    required String name,
    WarehouseLocation? location,
    required bool isActive,
  });

  Future<Either<Failure, WarehouseEntity>> updateWarehouse({
    required String id,
    required String name,
    WarehouseLocation? location,
    required bool isActive,
  });

  Future<Either<Failure, void>> deleteWarehouse(String id);
}
