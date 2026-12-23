import 'package:equatable/equatable.dart';
import 'package:pacak/features/warehouse/domain/entity/warehouse_entity.dart';

abstract class WarehouseState extends Equatable {
  const WarehouseState();

  @override
  List<Object?> get props => [];
}

class WarehouseInitial extends WarehouseState {
  const WarehouseInitial();
}

class WarehouseLoading extends WarehouseState {
  const WarehouseLoading();
}

class WarehouseLoaded extends WarehouseState {
  final List<WarehouseEntity> warehouses;
  final String? message;

  const WarehouseLoaded({required this.warehouses, this.message});

  @override
  List<Object?> get props => [warehouses, message];
}

class WarehouseError extends WarehouseState {
  final String message;

  const WarehouseError({required this.message});

  @override
  List<Object?> get props => [message];
}
