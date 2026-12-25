import 'package:equatable/equatable.dart';
import 'package:pacak/features/inventory/domain/entity/inventory_entity.dart';

enum ConflictResolutionChoice { keepLocal, acceptServer }

class SyncConflictInfo extends Equatable {
  final int outboxId;
  final String operationId;
  final String entityId;
  final String operation;
  final InventoryEntity localItem;
  final InventoryEntity serverItem;
  final InventoryEntity? baseItem;

  const SyncConflictInfo({
    required this.outboxId,
    required this.operationId,
    required this.entityId,
    required this.operation,
    required this.localItem,
    required this.serverItem,
    this.baseItem,
  });

  @override
  List<Object?> get props => [
        outboxId,
        operationId,
        entityId,
        operation,
        localItem,
        serverItem,
        baseItem,
      ];
}

class SyncRollbackInfo extends Equatable {
  final String entityId;
  final String operation;
  final String message;

  const SyncRollbackInfo({
    required this.entityId,
    required this.operation,
    required this.message,
  });

  @override
  List<Object?> get props => [entityId, operation, message];
}

sealed class SyncDrainResult extends Equatable {
  const SyncDrainResult();

  List<SyncRollbackInfo> get rollbacks => const [];

  @override
  List<Object?> get props => [];
}

class SyncDrainSuccess extends SyncDrainResult {
  @override
  final List<SyncRollbackInfo> rollbacks;
  final DateTime syncedAt;

  const SyncDrainSuccess({
    required this.rollbacks,
    required this.syncedAt,
  });

  @override
  List<Object?> get props => [rollbacks, syncedAt];
}

class SyncDrainPausedOnConflict extends SyncDrainResult {
  final SyncConflictInfo conflict;
  @override
  final List<SyncRollbackInfo> rollbacks;

  const SyncDrainPausedOnConflict({
    required this.conflict,
    this.rollbacks = const [],
  });

  @override
  List<Object?> get props => [conflict, rollbacks];
}

class SyncDrainTransientError extends SyncDrainResult {
  final String message;
  @override
  final List<SyncRollbackInfo> rollbacks;

  const SyncDrainTransientError({
    required this.message,
    this.rollbacks = const [],
  });

  @override
  List<Object?> get props => [message, rollbacks];
}
