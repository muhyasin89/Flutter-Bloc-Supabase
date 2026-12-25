import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class InventoryItems extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  IntColumn get productId => integer()();
  IntColumn get warehouseId => integer()();
  TextColumn get qualityOnHand => text().nullable()();
  TextColumn get qualityReserve => text().nullable()();
  TextColumn get reorderLevel => text().nullable()();
  IntColumn get serverVersion => integer().withDefault(const Constant(0))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SyncOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get operationId => text().unique()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operation => text()();
  TextColumn get payloadJson => text()();
  TextColumn get preEditSnapshotJson => text().nullable()();
  IntColumn get expectedServerVersion =>
      integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get conflictServerPayloadJson => text().nullable()();
  TextColumn get errorMessage => text().nullable()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(
  tables: [InventoryItems, SyncOutbox],
  daos: [InventoryDao, SyncOutboxDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  factory AppDatabase.defaults() {
    return AppDatabase(driftDatabase(name: 'pacak_inventory_db'));
  }

  @override
  int get schemaVersion => 1;
}

@DriftAccessor(tables: [InventoryItems, SyncOutbox])
class InventoryDao extends DatabaseAccessor<AppDatabase>
    with _$InventoryDaoMixin {
  InventoryDao(super.attachedDatabase);

  Stream<List<InventoryItem>> watchActiveItems() {
    return (select(inventoryItems)
          ..where((t) => t.isDeleted.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<List<InventoryItem>> getActiveItems() {
    return (select(inventoryItems)
          ..where((t) => t.isDeleted.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<InventoryItem?> getItemById(String id) {
    return (select(inventoryItems)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> upsertItem(InventoryItemsCompanion entry) {
    return into(inventoryItems).insertOnConflictUpdate(entry);
  }

  Future<void> upsertAllItems(List<InventoryItemsCompanion> entries) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(inventoryItems, entries);
    });
  }

  Future<int> deleteItemById(String id) {
    return (delete(inventoryItems)..where((t) => t.id.equals(id))).go();
  }

  /// Relational query joining InventoryItems with pending/conflicted SyncOutbox rows.
  Future<Set<String>> getDirtyEntityIds() async {
    final query = selectOnly(inventoryItems)
      ..addColumns([inventoryItems.id])
      ..join([
        innerJoin(
          syncOutbox,
          syncOutbox.entityId.equalsExp(inventoryItems.id) &
              syncOutbox.status.isIn(const ['pending', 'conflicted']),
        ),
      ]);
    final rows = await query.get();
    return rows
        .map((row) => row.read(inventoryItems.id))
        .whereType<String>()
        .toSet();
  }
}

@DriftAccessor(tables: [SyncOutbox])
class SyncOutboxDao extends DatabaseAccessor<AppDatabase>
    with _$SyncOutboxDaoMixin {
  SyncOutboxDao(super.attachedDatabase);

  Future<int> enqueue(SyncOutboxCompanion entry) {
    return into(syncOutbox).insert(entry);
  }

  Future<SyncOutboxData?> getNextPending() {
    return (select(syncOutbox)
          ..where((t) => t.status.equals('pending'))
          ..orderBy([(t) => OrderingTerm.asc(t.id)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<SyncOutboxData?> getConflictedRow() {
    return (select(syncOutbox)
          ..where((t) => t.status.equals('conflicted'))
          ..orderBy([(t) => OrderingTerm.asc(t.id)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<List<SyncOutboxData>> getPendingAndConflicted() {
    return (select(syncOutbox)
          ..where((t) => t.status.isIn(const ['pending', 'conflicted']))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Future<List<SyncOutboxData>> getFailedRows() {
    return (select(syncOutbox)
          ..where((t) => t.status.equals('failed'))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Stream<int> watchPendingCount() {
    final countExp = syncOutbox.id.count();
    final query = selectOnly(syncOutbox)
      ..addColumns([countExp])
      ..where(syncOutbox.status.isIn(const ['pending', 'conflicted']));
    return query.watchSingle().map((row) => row.read(countExp) ?? 0);
  }

  Future<int> countPendingAndConflicted() async {
    final rows = await getPendingAndConflicted();
    return rows.length;
  }

  Future<Set<String>> getPendingEntityIds() async {
    final rows = await getPendingAndConflicted();
    return rows.map((row) => row.entityId).toSet();
  }

  Future<void> markConflicted(int outboxId, String serverPayloadJson) {
    return (update(syncOutbox)..where((t) => t.id.equals(outboxId))).write(
      SyncOutboxCompanion(
        status: const Value('conflicted'),
        conflictServerPayloadJson: Value(serverPayloadJson),
      ),
    );
  }

  Future<void> resolveKeepLocal(int outboxId, int newExpectedServerVersion) {
    return (update(syncOutbox)..where((t) => t.id.equals(outboxId))).write(
      SyncOutboxCompanion(
        status: const Value('pending'),
        expectedServerVersion: Value(newExpectedServerVersion),
        conflictServerPayloadJson: const Value(null),
      ),
    );
  }

  Future<void> markFailed(int outboxId, String errorMessage) {
    return (update(syncOutbox)..where((t) => t.id.equals(outboxId))).write(
      SyncOutboxCompanion(
        status: const Value('failed'),
        errorMessage: Value(errorMessage),
      ),
    );
  }

  Future<void> failPendingForEntity(String entityId, String errorMessage) {
    return (update(syncOutbox)
          ..where(
            (t) => t.entityId.equals(entityId) & t.status.equals('pending'),
          ))
        .write(
      SyncOutboxCompanion(
        status: const Value('failed'),
        errorMessage: Value(errorMessage),
      ),
    );
  }

  Future<void> incrementRetry(int outboxId) async {
    final row = await (select(syncOutbox)..where((t) => t.id.equals(outboxId)))
        .getSingleOrNull();
    if (row == null) return;
    await (update(syncOutbox)..where((t) => t.id.equals(outboxId))).write(
      SyncOutboxCompanion(retryCount: Value(row.retryCount + 1)),
    );
  }

  Future<int> deleteById(int outboxId) {
    return (delete(syncOutbox)..where((t) => t.id.equals(outboxId))).go();
  }
}
