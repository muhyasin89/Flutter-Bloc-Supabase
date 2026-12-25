import 'package:equatable/equatable.dart';
import 'package:pacak/features/sync/domain/entities/sync_models.dart';

abstract class SyncState extends Equatable {
  final int pendingCount;
  final bool isOnline;

  const SyncState({
    this.pendingCount = 0,
    this.isOnline = true,
  });

  @override
  List<Object?> get props => [pendingCount, isOnline];
}

class SyncInitial extends SyncState {
  const SyncInitial() : super(pendingCount: 0, isOnline: true);
}

class SyncIdle extends SyncState {
  final DateTime? lastSyncedAt;

  const SyncIdle({
    required super.pendingCount,
    required super.isOnline,
    this.lastSyncedAt,
  });

  @override
  List<Object?> get props => [pendingCount, isOnline, lastSyncedAt];
}

class SyncInProgress extends SyncState {
  const SyncInProgress({
    required super.pendingCount,
    required super.isOnline,
  });
}

class SyncConflictDetected extends SyncState {
  final SyncConflictInfo conflict;

  const SyncConflictDetected({
    required this.conflict,
    required super.pendingCount,
    required super.isOnline,
  });

  @override
  List<Object?> get props => [conflict, pendingCount, isOnline];
}

class SyncRollbackOccurred extends SyncState {
  final SyncRollbackInfo rollback;

  const SyncRollbackOccurred({
    required this.rollback,
    required super.pendingCount,
    required super.isOnline,
  });

  @override
  List<Object?> get props => [rollback, pendingCount, isOnline];
}

class SyncFailure extends SyncState {
  final String message;

  const SyncFailure({
    required this.message,
    required super.pendingCount,
    required super.isOnline,
  });

  @override
  List<Object?> get props => [message, pendingCount, isOnline];
}
