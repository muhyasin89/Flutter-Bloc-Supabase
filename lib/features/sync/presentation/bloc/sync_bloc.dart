import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/features/sync/data/sync_engine.dart';
import 'package:pacak/features/sync/domain/entities/sync_models.dart';
import 'package:pacak/features/sync/presentation/bloc/sync_event.dart';
import 'package:pacak/features/sync/presentation/bloc/sync_state.dart';

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final SyncEngine syncEngine;
  final Connectivity connectivity;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  StreamSubscription<int>? _pendingCountSub;
  bool _isOnline = true;
  int _pendingCount = 0;

  SyncBloc({
    required this.syncEngine,
    required this.connectivity,
  }) : super(const SyncInitial()) {
    on<SyncStarted>(_onStarted);
    on<SyncRequested>(_onSyncRequested, transformer: droppable());
    on<SyncConflictResolved>(
      _onConflictResolved,
      transformer: sequential(),
    );
    on<SyncConnectivityUpdated>(_onConnectivityUpdated);
    on<SyncPendingCountUpdated>(_onPendingCountUpdated);
  }

  FutureOr<void> _onStarted(
    SyncStarted event,
    Emitter<SyncState> emit,
  ) async {
    await _connectivitySub?.cancel();
    await _pendingCountSub?.cancel();

    final initialResults = await connectivity.checkConnectivity();
    _isOnline = _hasConnection(initialResults);
    _pendingCount = await syncEngine.getPendingCount();

    final activeConflict = await syncEngine.getActiveConflict();
    if (activeConflict != null) {
      emit(
        SyncConflictDetected(
          conflict: activeConflict,
          pendingCount: _pendingCount,
          isOnline: _isOnline,
        ),
      );
    } else {
      emit(SyncIdle(pendingCount: _pendingCount, isOnline: _isOnline));
    }

    _connectivitySub = connectivity.onConnectivityChanged.listen((results) {
      add(SyncConnectivityUpdated(isOnline: _hasConnection(results)));
    });

    _pendingCountSub = syncEngine.watchPendingCount().listen((count) {
      add(SyncPendingCountUpdated(pendingCount: count));
    });

    if (_isOnline && activeConflict == null) {
      add(const SyncRequested());
    }
  }

  FutureOr<void> _onConnectivityUpdated(
    SyncConnectivityUpdated event,
    Emitter<SyncState> emit,
  ) {
    _isOnline = event.isOnline;

    if (!_isOnline) {
      if (state is! SyncConflictDetected && state is! SyncInProgress) {
        emit(SyncIdle(pendingCount: _pendingCount, isOnline: false));
      }
      return null;
    }

    if (state is! SyncConflictDetected) {
      add(const SyncRequested());
    }
  }

  FutureOr<void> _onPendingCountUpdated(
    SyncPendingCountUpdated event,
    Emitter<SyncState> emit,
  ) {
    _pendingCount = event.pendingCount;

    if (state is SyncConflictDetected) return null;

    if (state is SyncIdle) {
      emit(
        SyncIdle(
          pendingCount: _pendingCount,
          isOnline: _isOnline,
          lastSyncedAt: (state as SyncIdle).lastSyncedAt,
        ),
      );
    }

    if (_isOnline && _pendingCount > 0 && state is! SyncInProgress) {
      add(const SyncRequested());
    }
  }

  FutureOr<void> _onSyncRequested(
    SyncRequested event,
    Emitter<SyncState> emit,
  ) async {
    final results = await connectivity.checkConnectivity();
    _isOnline = _hasConnection(results);
    _pendingCount = await syncEngine.getPendingCount();

    if (!_isOnline) {
      emit(SyncIdle(pendingCount: _pendingCount, isOnline: false));
      return;
    }

    emit(SyncInProgress(pendingCount: _pendingCount, isOnline: true));

    // Loop with a final dirty-check pass so mutations queued while droppable()
    // ignored intermediate connectivity flaps still flush before settling.
    while (true) {
      final result = await syncEngine.drainAndSync();
      _pendingCount = await syncEngine.getPendingCount();

      for (final rollback in result.rollbacks) {
        emit(
          SyncRollbackOccurred(
            rollback: rollback,
            pendingCount: _pendingCount,
            isOnline: _isOnline,
          ),
        );
      }

      switch (result) {
        case SyncDrainPausedOnConflict(:final conflict):
          emit(
            SyncConflictDetected(
              conflict: conflict,
              pendingCount: _pendingCount,
              isOnline: _isOnline,
            ),
          );
          return;

        case SyncDrainTransientError(:final message):
          emit(
            SyncFailure(
              message: message,
              pendingCount: _pendingCount,
              isOnline: _isOnline,
            ),
          );
          return;

        case SyncDrainSuccess(:final syncedAt):
          final dirty = await syncEngine.hasPendingOutbox();
          final stillOnline = _hasConnection(
            await connectivity.checkConnectivity(),
          );
          if (dirty && stillOnline) {
            continue;
          }
          emit(
            SyncIdle(
              pendingCount: _pendingCount,
              isOnline: stillOnline,
              lastSyncedAt: syncedAt,
            ),
          );
          return;
      }
    }
  }

  FutureOr<void> _onConflictResolved(
    SyncConflictResolved event,
    Emitter<SyncState> emit,
  ) async {
    await syncEngine.resolveConflict(
      outboxId: event.outboxId,
      choice: event.choice,
    );
    _pendingCount = await syncEngine.getPendingCount();
    emit(SyncIdle(pendingCount: _pendingCount, isOnline: _isOnline));
    add(const SyncRequested());
  }

  bool _hasConnection(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }

  @override
  Future<void> close() async {
    await _connectivitySub?.cancel();
    await _pendingCountSub?.cancel();
    return super.close();
  }
}
