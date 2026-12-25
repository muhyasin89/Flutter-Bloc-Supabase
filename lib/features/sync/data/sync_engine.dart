import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pacak/core/database/app_database.dart';
import 'package:pacak/core/error/exceptions.dart';
import 'package:pacak/features/inventory/data/datasources/inventory_remote_datasource.dart';
import 'package:pacak/features/inventory/data/models/inventory_models.dart';
import 'package:pacak/features/sync/domain/entities/sync_models.dart';

class SyncEngine {
  final AppDatabase database;
  final InventoryRemoteDatasource remoteDataSource;

  const SyncEngine({
    required this.database,
    required this.remoteDataSource,
  });

  Stream<int> watchPendingCount() => database.syncOutboxDao.watchPendingCount();

  Future<int> getPendingCount() =>
      database.syncOutboxDao.countPendingAndConflicted();

  Future<bool> hasPendingOutbox() async => (await getPendingCount()) > 0;

  Future<SyncConflictInfo?> getActiveConflict() async {
    final row = await database.syncOutboxDao.getConflictedRow();
    if (row == null || row.conflictServerPayloadJson == null) return null;
    final serverPayload = Map<String, dynamic>.from(
      jsonDecode(row.conflictServerPayloadJson!) as Map,
    );
    return _buildConflictInfo(row, serverPayload);
  }

  /// Strict Push-Outbox-First, Pull-Deltas-Second pipeline.
  Future<SyncDrainResult> drainAndSync() async {
    final existingConflict = await getActiveConflict();
    if (existingConflict != null) {
      return SyncDrainPausedOnConflict(conflict: existingConflict);
    }

    final rollbacks = <SyncRollbackInfo>[];

    while (true) {
      final nextRow = await database.syncOutboxDao.getNextPending();
      if (nextRow == null) break;

      try {
        final serverItem = await _pushOutboxRow(nextRow);
        await _commitPushedRow(nextRow, serverItem);
      } on SyncConflictException catch (e) {
        await database.transaction(() async {
          await database.syncOutboxDao.markConflicted(
            nextRow.id,
            jsonEncode(e.serverPayload),
          );
        });
        final conflict = await _buildConflictInfo(nextRow, e.serverPayload);
        return SyncDrainPausedOnConflict(
          conflict: conflict,
          rollbacks: rollbacks,
        );
      } on PermanentSyncException catch (e) {
        await _rollbackAndQuarantine(nextRow, e.message);
        rollbacks.add(
          SyncRollbackInfo(
            entityId: nextRow.entityId,
            operation: nextRow.operation,
            message: e.message,
          ),
        );
      } on ServerException catch (e) {
        await database.syncOutboxDao.incrementRetry(nextRow.id);
        return SyncDrainTransientError(
          message: e.message,
          rollbacks: rollbacks,
        );
      } catch (e) {
        await database.syncOutboxDao.incrementRetry(nextRow.id);
        return SyncDrainTransientError(
          message: e.toString(),
          rollbacks: rollbacks,
        );
      }
    }

    // Step 2: Pull server deltas ONLY after the outbox has fully drained.
    try {
      final remoteItems = await remoteDataSource.fetchRemoteItems();
      final dirtyIds = await database.inventoryDao.getDirtyEntityIds();
      final cleanCompanions = remoteItems
          .where((item) => !dirtyIds.contains(item.id))
          .map((item) => item.toDriftCompanion())
          .toList();

      if (cleanCompanions.isNotEmpty) {
        await database.inventoryDao.upsertAllItems(cleanCompanions);
      }
    } on ServerException catch (e) {
      return SyncDrainTransientError(message: e.message, rollbacks: rollbacks);
    } catch (e) {
      return SyncDrainTransientError(
        message: e.toString(),
        rollbacks: rollbacks,
      );
    }

    return SyncDrainSuccess(
      rollbacks: rollbacks,
      syncedAt: DateTime.now().toUtc(),
    );
  }

  Future<void> resolveConflict({
    required int outboxId,
    required ConflictResolutionChoice choice,
  }) async {
    final row = await (database.select(database.syncOutbox)
          ..where((t) => t.id.equals(outboxId)))
        .getSingleOrNull();
    if (row == null || row.conflictServerPayloadJson == null) return;

    final serverJson = Map<String, dynamic>.from(
      jsonDecode(row.conflictServerPayloadJson!) as Map,
    );
    final serverItem = InventoryModel.fromJson(serverJson);

    await database.transaction(() async {
      switch (choice) {
        case ConflictResolutionChoice.keepLocal:
          await database.syncOutboxDao.resolveKeepLocal(
            outboxId,
            serverItem.serverVersion,
          );
          await _updateLocalServerVersion(
            row.entityId,
            serverItem.serverVersion,
          );
          break;
        case ConflictResolutionChoice.acceptServer:
          await database.inventoryDao.upsertItem(serverItem.toDriftCompanion());
          await database.syncOutboxDao.deleteById(outboxId);
          await _rebasePendingVersions(row.entityId, serverItem.serverVersion);
          break;
      }
    });
  }

  Future<InventoryModel> _pushOutboxRow(SyncOutboxData row) {
    final payload = Map<String, dynamic>.from(
      jsonDecode(row.payloadJson) as Map,
    );

    switch (row.operation) {
      case 'CREATE':
        return remoteDataSource.pushCreate(
          operationId: row.operationId,
          payload: payload,
        );
      case 'UPDATE':
        return remoteDataSource.pushUpdate(
          operationId: row.operationId,
          id: row.entityId,
          expectedServerVersion: row.expectedServerVersion,
          payload: payload,
        );
      case 'DELETE':
        return remoteDataSource.pushDelete(
          operationId: row.operationId,
          id: row.entityId,
          expectedServerVersion: row.expectedServerVersion,
          payload: payload,
        );
      default:
        throw PermanentSyncException(
          statusCode: 400,
          message: 'Unsupported outbox operation: ${row.operation}',
        );
    }
  }

  Future<void> _commitPushedRow(
    SyncOutboxData row,
    InventoryModel serverItem,
  ) async {
    await database.transaction(() async {
      await database.syncOutboxDao.deleteById(row.id);

      final remainingForEntity = await (database.select(database.syncOutbox)
            ..where(
              (t) =>
                  t.entityId.equals(row.entityId) & t.status.equals('pending'),
            ))
          .get();

      if (remainingForEntity.isEmpty) {
        await database.inventoryDao.upsertItem(serverItem.toDriftCompanion());
      } else {
        await _updateLocalServerVersion(row.entityId, serverItem.serverVersion);
        await _rebasePendingVersions(row.entityId, serverItem.serverVersion);
      }
    });
  }

  Future<void> _rollbackAndQuarantine(
    SyncOutboxData row,
    String errorMessage,
  ) async {
    await database.transaction(() async {
      if (row.preEditSnapshotJson != null) {
        final snapshotJson = Map<String, dynamic>.from(
          jsonDecode(row.preEditSnapshotJson!) as Map,
        );
        final snapshot = InventoryModel.fromJson(snapshotJson);
        await database.inventoryDao.upsertItem(snapshot.toDriftCompanion());
      } else {
        await database.inventoryDao.deleteItemById(row.entityId);
      }

      await database.syncOutboxDao.markFailed(row.id, errorMessage);

      if (row.operation == 'CREATE') {
        await database.syncOutboxDao.failPendingForEntity(
          row.entityId,
          'Quarantined after CREATE failed: $errorMessage',
        );
      }
    });
  }

  Future<void> _updateLocalServerVersion(
    String entityId,
    int serverVersion,
  ) async {
    await (database.update(database.inventoryItems)
          ..where((t) => t.id.equals(entityId)))
        .write(InventoryItemsCompanion(serverVersion: Value(serverVersion)));
  }

  Future<void> _rebasePendingVersions(
    String entityId,
    int serverVersion,
  ) async {
    await (database.update(database.syncOutbox)
          ..where(
            (t) => t.entityId.equals(entityId) & t.status.equals('pending'),
          ))
        .write(
      SyncOutboxCompanion(expectedServerVersion: Value(serverVersion)),
    );
  }

  Future<SyncConflictInfo> _buildConflictInfo(
    SyncOutboxData row,
    Map<String, dynamic> serverPayload,
  ) async {
    final localRow = await database.inventoryDao.getItemById(row.entityId);
    final localItem = localRow != null
        ? InventoryModel.fromDrift(localRow)
        : InventoryModel.fromJson(
            Map<String, dynamic>.from(jsonDecode(row.payloadJson) as Map),
          );
    final serverItem = InventoryModel.fromJson(serverPayload);
    final baseItem = row.preEditSnapshotJson != null
        ? InventoryModel.fromJson(
            Map<String, dynamic>.from(
              jsonDecode(row.preEditSnapshotJson!) as Map,
            ),
          )
        : null;

    return SyncConflictInfo(
      outboxId: row.id,
      operationId: row.operationId,
      entityId: row.entityId,
      operation: row.operation,
      localItem: localItem,
      serverItem: serverItem,
      baseItem: baseItem,
    );
  }
}
