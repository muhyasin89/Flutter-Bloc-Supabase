import 'package:equatable/equatable.dart';
import 'package:pacak/features/sync/domain/entities/sync_models.dart';

abstract class SyncEvent extends Equatable {
  const SyncEvent();

  @override
  List<Object?> get props => [];
}

class SyncStarted extends SyncEvent {
  const SyncStarted();
}

class SyncRequested extends SyncEvent {
  const SyncRequested();
}

class SyncConflictResolved extends SyncEvent {
  final int outboxId;
  final ConflictResolutionChoice choice;

  const SyncConflictResolved({
    required this.outboxId,
    required this.choice,
  });

  @override
  List<Object?> get props => [outboxId, choice];
}

class SyncConnectivityUpdated extends SyncEvent {
  final bool isOnline;

  const SyncConnectivityUpdated({required this.isOnline});

  @override
  List<Object?> get props => [isOnline];
}

class SyncPendingCountUpdated extends SyncEvent {
  final int pendingCount;

  const SyncPendingCountUpdated({required this.pendingCount});

  @override
  List<Object?> get props => [pendingCount];
}
