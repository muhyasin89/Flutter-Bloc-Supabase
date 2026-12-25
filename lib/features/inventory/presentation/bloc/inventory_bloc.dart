import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/features/inventory/domain/entity/inventory_entity.dart';
import 'package:pacak/features/inventory/domain/usecase/inventory_usecase.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_event.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_state.dart';

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final WatchInventoryItemsUsecase watchInventoryItemsUsecase;
  final CreateInventoryUsecase createInventoryUsecase;
  final UpdateInventoryUsecase updateInventoryUsecase;
  final DeleteInventoryUsecase deleteInventoryUsecase;

  InventoryBloc({
    required this.watchInventoryItemsUsecase,
    required this.createInventoryUsecase,
    required this.updateInventoryUsecase,
    required this.deleteInventoryUsecase,
  }) : super(const InventoryInitial()) {
    on<LoadInventoryRequested>(_onLoadInventory, transformer: restartable());
    on<CreateInventoryRequested>(
      _onCreateInventory,
      transformer: sequential(),
    );
    on<UpdateInventoryRequested>(
      _onUpdateInventory,
      transformer: sequential(),
    );
    on<DeleteInventoryRequested>(
      _onDeleteInventory,
      transformer: sequential(),
    );
  }

  FutureOr<void> _onLoadInventory(
    LoadInventoryRequested event,
    Emitter<InventoryState> emit,
  ) async {
    emit(const InventoryLoading());
    await emit.forEach<List<InventoryEntity>>(
      watchInventoryItemsUsecase(),
      onData: (items) => InventoryLoaded(items: items),
      onError: (error, _) => InventoryError(message: error.toString()),
    );
  }

  FutureOr<void> _onCreateInventory(
    CreateInventoryRequested event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await createInventoryUsecase(
      CreateInventoryParams(
        productId: event.productId,
        warehouseId: event.warehouseId,
        qualityOnHand: event.qualityOnHand,
        qualityReserve: event.qualityReserve,
        reorderLevel: event.reorderLevel,
      ),
    );

    result.fold(
      (failure) => emit(InventoryError(message: failure.message)),
      (_) {},
    );
  }

  FutureOr<void> _onUpdateInventory(
    UpdateInventoryRequested event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await updateInventoryUsecase(
      UpdateInventoryParams(
        id: event.id,
        productId: event.productId,
        warehouseId: event.warehouseId,
        qualityOnHand: event.qualityOnHand,
        qualityReserve: event.qualityReserve,
        reorderLevel: event.reorderLevel,
      ),
    );

    result.fold(
      (failure) => emit(InventoryError(message: failure.message)),
      (_) {},
    );
  }

  FutureOr<void> _onDeleteInventory(
    DeleteInventoryRequested event,
    Emitter<InventoryState> emit,
  ) async {
    final result = await deleteInventoryUsecase(event.id);

    result.fold(
      (failure) => emit(InventoryError(message: failure.message)),
      (_) {},
    );
  }
}
