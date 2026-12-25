import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:pacak/core/database/app_database.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/features/inventory/data/datasources/inventory_remote_datasource.dart';
import 'package:pacak/features/inventory/data/models/inventory_models.dart';
import 'package:pacak/features/inventory/domain/entity/inventory_entity.dart';
import 'package:pacak/features/inventory/domain/repository/inventory_repository.dart';
import 'package:uuid/uuid.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final AppDatabase database;
  final InventoryRemoteDatasource remoteDataSource;
  final Uuid uuid;

  InventoryRepositoryImpl({
    required this.database,
    required this.remoteDataSource,
    this.uuid = const Uuid(),
  });

  @override
  Stream<List<InventoryEntity>> watchInventoryItems() {
    return database.inventoryDao.watchActiveItems().map(
          (rows) => rows.map(InventoryModel.fromDrift).toList(),
        );
  }

  @override
  Future<Either<Failure, List<InventoryEntity>>> getInventoryItems() async {
    try {
      final rows = await database.inventoryDao.getActiveItems();
      return Right(rows.map(InventoryModel.fromDrift).toList());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, InventoryEntity>> getInventoryById(String id) async {
    try {
      final row = await database.inventoryDao.getItemById(id);
      if (row == null) {
        return const Left(CacheFailure('Inventory item not found'));
      }
      return Right(InventoryModel.fromDrift(row));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, InventoryEntity>> createInventory({
    required int productId,
    required int warehouseId,
    String? qualityOnHand,
    String? qualityReserve,
    String? reorderLevel,
  }) async {
    try {
      final now = DateTime.now().toUtc();
      final itemId = uuid.v4();
      final operationId = uuid.v4();

      final model = InventoryModel(
        id: itemId,
        userId: remoteDataSource.currentUserId,
        productId: productId,
        warehouseId: warehouseId,
        qualityOnHand: qualityOnHand,
        qualityReserve: qualityReserve,
        reorderLevel: reorderLevel,
        serverVersion: 0,
        isDeleted: false,
        createdAt: now,
        updatedAt: now,
      );

      await database.transaction(() async {
        await database.inventoryDao.upsertItem(model.toDriftCompanion());
        await database.syncOutboxDao.enqueue(
          SyncOutboxCompanion.insert(
            operationId: operationId,
            entityType: 'inventory_item',
            entityId: itemId,
            operation: 'CREATE',
            payloadJson: jsonEncode(model.toJson()),
            createdAt: now,
          ),
        );
      });

      return Right(model);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, InventoryEntity>> updateInventory({
    required String id,
    required int productId,
    required int warehouseId,
    String? qualityOnHand,
    String? qualityReserve,
    String? reorderLevel,
  }) async {
    try {
      final now = DateTime.now().toUtc();
      final operationId = uuid.v4();

      late InventoryModel updatedModel;
      final found = await database.transaction(() async {
        final existing = await database.inventoryDao.getItemById(id);
        if (existing == null || existing.isDeleted) {
          return false;
        }

        final previousModel = InventoryModel.fromDrift(existing);
        updatedModel = InventoryModel(
          id: existing.id,
          userId: existing.userId,
          productId: productId,
          warehouseId: warehouseId,
          qualityOnHand: qualityOnHand,
          qualityReserve: qualityReserve,
          reorderLevel: reorderLevel,
          serverVersion: existing.serverVersion,
          isDeleted: false,
          createdAt: existing.createdAt,
          updatedAt: now,
          deletedAt: null,
        );

        await database.inventoryDao.upsertItem(updatedModel.toDriftCompanion());
        await database.syncOutboxDao.enqueue(
          SyncOutboxCompanion.insert(
            operationId: operationId,
            entityType: 'inventory_item',
            entityId: id,
            operation: 'UPDATE',
            payloadJson: jsonEncode(updatedModel.toJson()),
            preEditSnapshotJson: Value(jsonEncode(previousModel.toJson())),
            expectedServerVersion: Value(existing.serverVersion),
            createdAt: now,
          ),
        );
        return true;
      });

      if (!found) {
        return const Left(CacheFailure('Inventory item not found'));
      }

      return Right(updatedModel);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteInventory(String id) async {
    try {
      final now = DateTime.now().toUtc();
      final operationId = uuid.v4();

      final found = await database.transaction(() async {
        final existing = await database.inventoryDao.getItemById(id);
        if (existing == null || existing.isDeleted) {
          return false;
        }

        final previousModel = InventoryModel.fromDrift(existing);
        final deletedModel = previousModel.copyWith(
          isDeleted: true,
          updatedAt: now,
          deletedAt: now,
        );

        await database.inventoryDao.upsertItem(deletedModel.toDriftCompanion());
        await database.syncOutboxDao.enqueue(
          SyncOutboxCompanion.insert(
            operationId: operationId,
            entityType: 'inventory_item',
            entityId: id,
            operation: 'DELETE',
            payloadJson: jsonEncode(deletedModel.toJson()),
            preEditSnapshotJson: Value(jsonEncode(previousModel.toJson())),
            expectedServerVersion: Value(existing.serverVersion),
            createdAt: now,
          ),
        );
        return true;
      });

      if (!found) {
        return const Left(CacheFailure('Inventory item not found'));
      }

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
