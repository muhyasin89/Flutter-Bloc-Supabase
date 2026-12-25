import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pacak/core/database/app_database.dart';
import 'package:pacak/core/error/exceptions.dart';
import 'package:pacak/features/inventory/data/datasources/inventory_remote_datasource.dart';
import 'package:pacak/features/inventory/data/models/inventory_models.dart';
import 'package:pacak/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:pacak/features/inventory/domain/usecase/inventory_usecase.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_bloc.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_event.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_state.dart';
import 'package:pacak/features/sync/data/sync_engine.dart';
import 'package:pacak/features/sync/domain/entities/sync_models.dart';
import 'package:pacak/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:pacak/features/sync/presentation/bloc/sync_event.dart';
import 'package:pacak/features/sync/presentation/bloc/sync_state.dart';

class FakeConnectivity implements Connectivity {
  final StreamController<List<ConnectivityResult>> _controller =
      StreamController<List<ConnectivityResult>>.broadcast();
  List<ConnectivityResult> current;

  FakeConnectivity({
    this.current = const [ConnectivityResult.wifi],
  });

  void setOnline(bool online) {
    current = online
        ? const [ConnectivityResult.wifi]
        : const [ConnectivityResult.none];
    _controller.add(current);
  }

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => current;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      _controller.stream;

  Future<void> dispose() => _controller.close();
}

class FakeRemoteDatasource implements InventoryRemoteDatasource {
  final Map<String, InventoryModel> serverRecords = {};
  final List<String> callLog = [];
  final Set<String> seenOperationIds = {};

  Completer<void>? createGate;
  PermanentSyncException? permanentErrorForId;
  bool throwConflictOnUpdateIfVersionMismatch = true;

  @override
  String? get currentUserId => 'user-123';

  @override
  Future<List<InventoryModel>> fetchRemoteItems() async {
    callLog.add('FETCH');
    return serverRecords.values.toList();
  }

  @override
  Future<InventoryModel> pushCreate({
    required String operationId,
    required Map<String, dynamic> payload,
  }) async {
    callLog.add('CREATE:${payload['id']}');
    if (createGate != null) {
      await createGate!.future;
    }

    final id = payload['id'].toString();
    if (permanentErrorForId != null && id == permanentErrorForId!.message) {
      throw permanentErrorForId!;
    }

    if (seenOperationIds.contains(operationId) && serverRecords.containsKey(id)) {
      return serverRecords[id]!;
    }
    seenOperationIds.add(operationId);

    final created = InventoryModel.fromJson({
      ...payload,
      'server_version': 1,
      'is_deleted': false,
    });
    serverRecords[id] = created;
    return created;
  }

  @override
  Future<InventoryModel> pushUpdate({
    required String operationId,
    required String id,
    required int expectedServerVersion,
    required Map<String, dynamic> payload,
  }) async {
    callLog.add('UPDATE:$id@v$expectedServerVersion');
    if (permanentErrorForId != null && id == 'poisoned-id') {
      throw permanentErrorForId!;
    }

    final existing = serverRecords[id];
    if (existing == null) {
      throw const PermanentSyncException(
        statusCode: 404,
        message: 'Not found on server',
      );
    }

    if (throwConflictOnUpdateIfVersionMismatch &&
        existing.serverVersion != expectedServerVersion) {
      throw SyncConflictException(serverPayload: existing.toJson());
    }

    seenOperationIds.add(operationId);
    final updated = InventoryModel.fromJson({
      ...payload,
      'server_version': existing.serverVersion + 1,
      'is_deleted': false,
    });
    serverRecords[id] = updated;
    return updated;
  }

  @override
  Future<InventoryModel> pushDelete({
    required String operationId,
    required String id,
    required int expectedServerVersion,
    required Map<String, dynamic> payload,
  }) async {
    callLog.add('DELETE:$id@v$expectedServerVersion');
    final existing = serverRecords[id];
    if (existing == null) {
      throw const PermanentSyncException(
        statusCode: 404,
        message: 'Not found on server',
      );
    }
    if (existing.serverVersion != expectedServerVersion) {
      throw SyncConflictException(serverPayload: existing.toJson());
    }

    seenOperationIds.add(operationId);
    final deleted = existing.copyWith(
      isDeleted: true,
      serverVersion: existing.serverVersion + 1,
      deletedAt: DateTime.now().toUtc(),
    );
    serverRecords[id] = deleted;
    return deleted;
  }
}

void main() {
  late AppDatabase db;
  late FakeRemoteDatasource remote;
  late FakeConnectivity connectivity;
  late InventoryRepositoryImpl repository;
  late SyncEngine syncEngine;
  late InventoryBloc inventoryBloc;
  late SyncBloc syncBloc;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    remote = FakeRemoteDatasource();
    connectivity = FakeConnectivity(current: const [ConnectivityResult.none]);
    repository = InventoryRepositoryImpl(
      database: db,
      remoteDataSource: remote,
    );
    syncEngine = SyncEngine(database: db, remoteDataSource: remote);
    inventoryBloc = InventoryBloc(
      watchInventoryItemsUsecase: WatchInventoryItemsUsecase(
        repository: repository,
      ),
      createInventoryUsecase: CreateInventoryUsecase(repository: repository),
      updateInventoryUsecase: UpdateInventoryUsecase(repository: repository),
      deleteInventoryUsecase: DeleteInventoryUsecase(repository: repository),
    );
    syncBloc = SyncBloc(syncEngine: syncEngine, connectivity: connectivity);
  });

  tearDown(() async {
    await syncBloc.close();
    await inventoryBloc.close();
    await connectivity.dispose();
    await db.close();
  });

  test(
    'preserves causal CREATE -> UPDATE -> DELETE ordering offline and pushes outbox before pulling deltas',
    () async {
      // Seed a server record created by another device to verify Push-First, Pull-Second.
      final now = DateTime.now().toUtc();
      remote.serverRecords['server-item-1'] = InventoryModel(
        id: 'server-item-1',
        productId: 99,
        warehouseId: 5,
        qualityOnHand: '42',
        serverVersion: 1,
        createdAt: now,
        updatedAt: now,
      );

      inventoryBloc.add(const LoadInventoryRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // 1. Offline CREATE
      inventoryBloc.add(
        const CreateInventoryRequested(
          productId: 10,
          warehouseId: 1,
          qualityOnHand: '5',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final createdItems = await db.inventoryDao.getActiveItems();
      expect(createdItems, hasLength(1));
      final itemId = createdItems.first.id;
      expect(createdItems.first.serverVersion, 0);

      // 2. Offline UPDATE on same UUID v4
      inventoryBloc.add(
        UpdateInventoryRequested(
          id: itemId,
          productId: 10,
          warehouseId: 1,
          qualityOnHand: '15',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // 3. Offline soft-DELETE on same UUID v4
      inventoryBloc.add(DeleteInventoryRequested(id: itemId));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Optimistic SQLite reflects soft delete immediately.
      expect(await db.inventoryDao.getActiveItems(), isEmpty);

      final outboxRows = await db.syncOutboxDao.getPendingAndConflicted();
      expect(outboxRows.map((r) => r.operation).toList(), [
        'CREATE',
        'UPDATE',
        'DELETE',
      ]);
      expect(outboxRows.map((r) => r.operationId).toSet(), hasLength(3));
      expect(outboxRows[1].preEditSnapshotJson, isNotNull);
      expect(outboxRows[2].preEditSnapshotJson, isNotNull);

      // Reconnect and drain via SyncBloc.
      syncBloc.add(const SyncStarted());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      connectivity.setOnline(true);
      await Future<void>.delayed(const Duration(milliseconds: 120));

      // Strict causal order + PUSH before FETCH!
      expect(remote.callLog, [
        'CREATE:$itemId',
        'UPDATE:$itemId@v1',
        'DELETE:$itemId@v2',
        'FETCH',
      ]);
      expect(await db.syncOutboxDao.getPendingAndConflicted(), isEmpty);

      // Delta pull synced the remote item after outbox drained.
      final activeAfterSync = await db.inventoryDao.getActiveItems();
      expect(activeAfterSync.map((e) => e.id), ['server-item-1']);
    },
  );

  test(
    'droppable() drops redundant connectivity flap triggers while in-flight without duplicate server writes',
    () async {
      connectivity.current = const [ConnectivityResult.wifi];
      await repository.createInventory(
        productId: 7,
        warehouseId: 2,
        qualityOnHand: '12',
      );
      final localItems = await db.inventoryDao.getActiveItems();
      final itemId = localItems.first.id;

      remote.createGate = Completer<void>();

      syncBloc.add(const SyncRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // Rapid connectivity flaps / manual triggers while first HTTP call is suspended.
      syncBloc.add(const SyncRequested());
      syncBloc.add(const SyncRequested());
      syncBloc.add(const SyncRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // Only one CREATE was sent in-flight!
      expect(
        remote.callLog.where((c) => c == 'CREATE:$itemId').length,
        1,
      );

      // Release in-flight request.
      remote.createGate!.complete();
      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(
        remote.callLog.where((c) => c == 'CREATE:$itemId').length,
        1,
      );
      expect(await db.syncOutboxDao.getPendingAndConflicted(), isEmpty);
    },
  );

  test(
    'pauses on 409 Conflict, emits SyncConflictDetected with 3-way payloads, and resumes after Keep Local',
    () async {
      final now = DateTime.now().toUtc();
      // Seed synced item B locally at v1 and advance server to v2.
      final itemBLocal = InventoryModel(
        id: 'item-b',
        productId: 20,
        warehouseId: 2,
        qualityOnHand: '10',
        serverVersion: 1,
        createdAt: now,
        updatedAt: now,
      );
      await db.inventoryDao.upsertItem(itemBLocal.toDriftCompanion());

      remote.serverRecords['item-b'] = itemBLocal.copyWith(
        qualityOnHand: '50',
        serverVersion: 2,
      );

      // Queue #1: CREATE item A, #2: UPDATE item B (will 409!), #3: CREATE item C.
      await repository.createInventory(productId: 1, warehouseId: 1);
      await repository.updateInventory(
        id: 'item-b',
        productId: 20,
        warehouseId: 2,
        qualityOnHand: '99',
      );
      await repository.createInventory(productId: 3, warehouseId: 1);

      connectivity.current = const [ConnectivityResult.wifi];
      final emittedStates = <SyncState>[];
      final sub = syncBloc.stream.listen(emittedStates.add);

      syncBloc.add(const SyncRequested());
      await Future<void>.delayed(const Duration(milliseconds: 100));

      final conflictState = emittedStates.whereType<SyncConflictDetected>().single;
      expect(conflictState.conflict.entityId, 'item-b');
      expect(conflictState.conflict.baseItem?.qualityOnHand, '10');
      expect(conflictState.conflict.localItem.qualityOnHand, '99');
      expect(conflictState.conflict.serverItem.qualityOnHand, '50');
      expect(conflictState.conflict.serverItem.serverVersion, 2);

      // Queue paused at #2 — #3 and FETCH have NOT executed yet!
      expect(remote.callLog.any((c) => c.startsWith('FETCH')), isFalse);
      final remainingBeforeResolve =
          await db.syncOutboxDao.getPendingAndConflicted();
      expect(remainingBeforeResolve, hasLength(2));
      expect(remainingBeforeResolve.first.status, 'conflicted');

      // Resolve with Keep Local -> rebases to v2 and drains #2 (becomes v3) + #3.
      syncBloc.add(
        SyncConflictResolved(
          outboxId: conflictState.conflict.outboxId,
          choice: ConflictResolutionChoice.keepLocal,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 120));

      expect(await db.syncOutboxDao.getPendingAndConflicted(), isEmpty);
      expect(remote.serverRecords['item-b']?.qualityOnHand, '99');
      expect(remote.serverRecords['item-b']?.serverVersion, 3);
      expect(remote.callLog.last, 'FETCH');

      await sub.cancel();
    },
  );

  test(
    'resolving 409 Conflict with Accept Server overwrites local row and resumes remaining queue',
    () async {
      final now = DateTime.now().toUtc();
      final base = InventoryModel(
        id: 'item-conflict',
        productId: 20,
        warehouseId: 2,
        qualityOnHand: '10',
        serverVersion: 1,
        createdAt: now,
        updatedAt: now,
      );
      await db.inventoryDao.upsertItem(base.toDriftCompanion());
      remote.serverRecords['item-conflict'] = base.copyWith(
        qualityOnHand: '75',
        serverVersion: 2,
      );

      await repository.updateInventory(
        id: 'item-conflict',
        productId: 20,
        warehouseId: 2,
        qualityOnHand: '33',
      );
      await repository.createInventory(
        productId: 30,
        warehouseId: 3,
        qualityOnHand: '5',
      );

      connectivity.current = const [ConnectivityResult.wifi];
      syncBloc.add(const SyncRequested());
      await Future<void>.delayed(const Duration(milliseconds: 100));

      final conflictState = syncBloc.state as SyncConflictDetected;
      syncBloc.add(
        SyncConflictResolved(
          outboxId: conflictState.conflict.outboxId,
          choice: ConflictResolutionChoice.acceptServer,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 120));

      final localItem = await db.inventoryDao.getItemById('item-conflict');
      expect(localItem?.qualityOnHand, '75');
      expect(localItem?.serverVersion, 2);
      expect(await db.syncOutboxDao.getPendingAndConflicted(), isEmpty);
      expect(remote.serverRecords.length, 2);
    },
  );

  test(
    'rolls back single poisoned row to preEditSnapshot on permanent 4xx and quarantines it without blocking later FIFO items',
    () async {
      final now = DateTime.now().toUtc();
      final poisoned = InventoryModel(
        id: 'poisoned-id',
        productId: 50,
        warehouseId: 4,
        qualityOnHand: '10',
        serverVersion: 1,
        createdAt: now,
        updatedAt: now,
      );
      await db.inventoryDao.upsertItem(poisoned.toDriftCompanion());
      remote.serverRecords['poisoned-id'] = poisoned;
      remote.permanentErrorForId = const PermanentSyncException(
        statusCode: 422,
        message: 'Quantity exceeds warehouse limit',
      );

      await repository.updateInventory(
        id: 'poisoned-id',
        productId: 50,
        warehouseId: 4,
        qualityOnHand: '999999',
      );
      // Verify optimistic write happened before sync.
      expect(
        (await db.inventoryDao.getItemById('poisoned-id'))?.qualityOnHand,
        '999999',
      );

      // Queue a second valid item after the poisoned row.
      final validResult = await repository.createInventory(
        productId: 51,
        warehouseId: 4,
        qualityOnHand: '8',
      );
      final validId = validResult.getOrElse(() => throw StateError('expected item')).id;

      connectivity.current = const [ConnectivityResult.wifi];
      final states = <SyncState>[];
      final sub = syncBloc.stream.listen(states.add);

      syncBloc.add(const SyncRequested());
      await Future<void>.delayed(const Duration(milliseconds: 120));

      // Poisoned row rolled back to pre-edit snapshot ('10') and quarantined!
      final restored = await db.inventoryDao.getItemById('poisoned-id');
      expect(restored?.qualityOnHand, '10');
      expect(restored?.serverVersion, 1);

      final failedRows = await db.syncOutboxDao.getFailedRows();
      expect(failedRows, hasLength(1));
      expect(failedRows.first.entityId, 'poisoned-id');

      // Subsequent valid item B still drained cleanly!
      expect(remote.serverRecords.containsKey(validId), isTrue);
      expect(await db.syncOutboxDao.getPendingAndConflicted(), isEmpty);
      expect(states.whereType<SyncRollbackOccurred>(), hasLength(1));

      await sub.cancel();
    },
  );

  blocTest<InventoryBloc, InventoryState>(
    'InventoryBloc emits optimistic state immediately from SQLite via sequential()',
    build: () => inventoryBloc,
    act: (bloc) async {
      bloc.add(const LoadInventoryRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(
        const CreateInventoryRequested(
          productId: 1,
          warehouseId: 2,
          qualityOnHand: '25',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    verify: (_) {
      final state = inventoryBloc.state;
      expect(state, isA<InventoryLoaded>());
      final items = (state as InventoryLoaded).items;
      expect(items, hasLength(1));
      expect(items.first.qualityOnHand, '25');
      expect(items.first.serverVersion, 0);
    },
  );
}
