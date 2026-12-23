import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/warehouse/domain/usecase/warehouse_usecase.dart';
import 'package:pacak/features/warehouse/presentation/bloc/warehouse_event.dart';
import 'package:pacak/features/warehouse/presentation/bloc/warehouse_state.dart';

class WarehouseBloc extends Bloc<WarehouseEvent, WarehouseState> {
  final GetWarehousesUsecase getWarehousesUsecase;
  final CreateWarehouseUsecase createWarehouseUsecase;
  final UpdateWarehouseUsecase updateWarehouseUsecase;
  final DeleteWarehouseUsecase deleteWarehouseUsecase;

  WarehouseBloc({
    required this.getWarehousesUsecase,
    required this.createWarehouseUsecase,
    required this.updateWarehouseUsecase,
    required this.deleteWarehouseUsecase,
  }) : super(const WarehouseInitial()) {
    on<LoadWarehousesRequested>(_onLoadWarehouses);
    on<CreateWarehouseRequested>(_onCreateWarehouse);
    on<UpdateWarehouseRequested>(_onUpdateWarehouse);
    on<DeleteWarehouseRequested>(_onDeleteWarehouse);
  }

  FutureOr<void> _onLoadWarehouses(
    LoadWarehousesRequested event,
    Emitter<WarehouseState> emit,
  ) async {
    emit(const WarehouseLoading());
    await _reloadWarehouses(emit);
  }

  FutureOr<void> _onCreateWarehouse(
    CreateWarehouseRequested event,
    Emitter<WarehouseState> emit,
  ) async {
    emit(const WarehouseLoading());
    final result = await createWarehouseUsecase(
      CreateWarehouseParams(
        name: event.name,
        location: event.location,
        isActive: event.isActive,
      ),
    );

    await result.fold(
      (failure) async => emit(WarehouseError(message: failure.message)),
      (_) => _reloadWarehouses(emit, successMessage: 'Warehouse created'),
    );
  }

  FutureOr<void> _onUpdateWarehouse(
    UpdateWarehouseRequested event,
    Emitter<WarehouseState> emit,
  ) async {
    emit(const WarehouseLoading());
    final result = await updateWarehouseUsecase(
      UpdateWarehouseParams(
        id: event.id,
        name: event.name,
        location: event.location,
        isActive: event.isActive,
      ),
    );

    await result.fold(
      (failure) async => emit(WarehouseError(message: failure.message)),
      (_) => _reloadWarehouses(emit, successMessage: 'Warehouse updated'),
    );
  }

  FutureOr<void> _onDeleteWarehouse(
    DeleteWarehouseRequested event,
    Emitter<WarehouseState> emit,
  ) async {
    emit(const WarehouseLoading());
    final result = await deleteWarehouseUsecase(event.id);

    await result.fold(
      (failure) async => emit(WarehouseError(message: failure.message)),
      (_) => _reloadWarehouses(emit, successMessage: 'Warehouse deleted'),
    );
  }

  Future<void> _reloadWarehouses(
    Emitter<WarehouseState> emit, {
    String? successMessage,
  }) async {
    final result = await getWarehousesUsecase(NoParams());
    result.fold(
      (failure) => emit(WarehouseError(message: failure.message)),
      (warehouses) => emit(
        WarehouseLoaded(warehouses: warehouses, message: successMessage),
      ),
    );
  }
}
