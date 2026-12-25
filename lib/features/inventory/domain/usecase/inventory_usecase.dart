import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/inventory/domain/entity/inventory_entity.dart';
import 'package:pacak/features/inventory/domain/repository/inventory_repository.dart';

class WatchInventoryItemsUsecase {
  final InventoryRepository repository;

  WatchInventoryItemsUsecase({required this.repository});

  Stream<List<InventoryEntity>> call() => repository.watchInventoryItems();
}

class GetInventoryItemsUsecase
    implements Usecase<List<InventoryEntity>, NoParams> {
  final InventoryRepository repository;

  GetInventoryItemsUsecase({required this.repository});

  @override
  Future<Either<Failure, List<InventoryEntity>>> call(NoParams params) {
    return repository.getInventoryItems();
  }
}

class GetInventoryByIdUsecase implements Usecase<InventoryEntity, String> {
  final InventoryRepository repository;

  GetInventoryByIdUsecase({required this.repository});

  @override
  Future<Either<Failure, InventoryEntity>> call(String id) {
    return repository.getInventoryById(id);
  }
}

class CreateInventoryUsecase
    implements Usecase<InventoryEntity, CreateInventoryParams> {
  final InventoryRepository repository;

  CreateInventoryUsecase({required this.repository});

  @override
  Future<Either<Failure, InventoryEntity>> call(
    CreateInventoryParams params,
  ) {
    return repository.createInventory(
      productId: params.productId,
      warehouseId: params.warehouseId,
      qualityOnHand: params.qualityOnHand,
      qualityReserve: params.qualityReserve,
      reorderLevel: params.reorderLevel,
    );
  }
}

class CreateInventoryParams extends Equatable {
  final int productId;
  final int warehouseId;
  final String? qualityOnHand;
  final String? qualityReserve;
  final String? reorderLevel;

  const CreateInventoryParams({
    required this.productId,
    required this.warehouseId,
    this.qualityOnHand,
    this.qualityReserve,
    this.reorderLevel,
  });

  @override
  List<Object?> get props => [
        productId,
        warehouseId,
        qualityOnHand,
        qualityReserve,
        reorderLevel,
      ];
}

class UpdateInventoryUsecase
    implements Usecase<InventoryEntity, UpdateInventoryParams> {
  final InventoryRepository repository;

  UpdateInventoryUsecase({required this.repository});

  @override
  Future<Either<Failure, InventoryEntity>> call(
    UpdateInventoryParams params,
  ) {
    return repository.updateInventory(
      id: params.id,
      productId: params.productId,
      warehouseId: params.warehouseId,
      qualityOnHand: params.qualityOnHand,
      qualityReserve: params.qualityReserve,
      reorderLevel: params.reorderLevel,
    );
  }
}

class UpdateInventoryParams extends Equatable {
  final String id;
  final int productId;
  final int warehouseId;
  final String? qualityOnHand;
  final String? qualityReserve;
  final String? reorderLevel;

  const UpdateInventoryParams({
    required this.id,
    required this.productId,
    required this.warehouseId,
    this.qualityOnHand,
    this.qualityReserve,
    this.reorderLevel,
  });

  @override
  List<Object?> get props => [
        id,
        productId,
        warehouseId,
        qualityOnHand,
        qualityReserve,
        reorderLevel,
      ];
}

class DeleteInventoryUsecase implements Usecase<void, String> {
  final InventoryRepository repository;

  DeleteInventoryUsecase({required this.repository});

  @override
  Future<Either<Failure, void>> call(String id) {
    return repository.deleteInventory(id);
  }
}
