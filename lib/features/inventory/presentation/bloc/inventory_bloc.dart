import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/inventory/domain/usecase/inventory_usecase.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_event.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_state.dart';

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final GetInventoryItemsUsecase getInventoryItemsUsecase;
  final CreateInventoryUsecase createInventoryUsecase;
  final UpdateInventoryUsecase updateInventoryUsecase;
  final DeleteInventoryUsecase deleteInventoryUsecase;

  InventoryBloc({
    required this.getInventoryItemsUsecase,
    required this.createInventoryUsecase,
    required this.updateInventoryUsecase,
    required this.deleteInventoryUsecase,
  }) : super(const InventoryInitial()) {
    on<LoadInventoryRequested>(_onLoadInventory);
    on<CreateInventoryRequested>(_onCreateInventory);
    on<UpdateInventoryRequested>(_onUpdateInventory);
    on<DeleteInventoryRequested>(_onDeleteInventory);
  }

  FutureOr<void> _onLoadInventory(
    LoadInventoryRequested event,
    Emitter<InventoryState> emit,
  ) async {
    emit(const InventoryLoading());
    await _reloadInventory(emit);
  }

  FutureOr<void> _onCreateInventory(
    CreateInventoryRequested event,
    Emitter<InventoryState> emit,
  ) async {
    emit(const InventoryLoading());
    final result = await createInventoryUsecase(
      CreateInventoryParams(
        productId: event.productId,
        warehouseId: event.warehouseId,
        qualityOnHand: event.qualityOnHand,
        qualityReserve: event.qualityReserve,
        reorderLevel: event.reorderLevel,
      ),
    );

    await result.fold(
      (failure) async => emit(InventoryError(message: failure.message)),
      (_) => _reloadInventory(emit, successMessage: 'Inventory created'),
    );
  }

  FutureOr<void> _onUpdateInventory(
    UpdateInventoryRequested event,
    Emitter<InventoryState> emit,
  ) async {
    emit(const InventoryLoading());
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

    await result.fold(
      (failure) async => emit(InventoryError(message: failure.message)),
      (_) => _reloadInventory(emit, successMessage: 'Inventory updated'),
    );
  }

  FutureOr<void> _onDeleteInventory(
    DeleteInventoryRequested event,
    Emitter<InventoryState> emit,
  ) async {
    emit(const InventoryLoading());
    final result = await deleteInventoryUsecase(event.id);

    await result.fold(
      (failure) async => emit(InventoryError(message: failure.message)),
      (_) => _reloadInventory(emit, successMessage: 'Inventory deleted'),
    );
  }

  Future<void> _reloadInventory(
    Emitter<InventoryState> emit, {
    String? successMessage,
  }) async {
    final result = await getInventoryItemsUsecase(NoParams());
    result.fold(
      (failure) => emit(InventoryError(message: failure.message)),
      (items) => emit(
        InventoryLoaded(items: items, message: successMessage),
      ),
    );
  }
}
