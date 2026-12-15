import 'package:equatable/equatable.dart';
import 'package:pacak/features/inventory/domain/entity/inventory_entity.dart';

abstract class InventoryState extends Equatable {
  const InventoryState();

  @override
  List<Object?> get props => [];
}

class InventoryInitial extends InventoryState {
  const InventoryInitial();
}

class InventoryLoading extends InventoryState {
  const InventoryLoading();
}

class InventoryLoaded extends InventoryState {
  final List<InventoryEntity> items;
  final String? message;

  const InventoryLoaded({required this.items, this.message});

  @override
  List<Object?> get props => [items, message];
}

class InventoryError extends InventoryState {
  final String message;

  const InventoryError({required this.message});

  @override
  List<Object?> get props => [message];
}
