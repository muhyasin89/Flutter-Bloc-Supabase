import 'package:equatable/equatable.dart';
import 'package:pacak/features/warehouse/domain/entity/warehouse_entity.dart';

abstract class WarehouseEvent extends Equatable {
  const WarehouseEvent();

  @override
  List<Object?> get props => [];
}

class LoadWarehousesRequested extends WarehouseEvent {
  const LoadWarehousesRequested();
}

class CreateWarehouseRequested extends WarehouseEvent {
  final String name;
  final WarehouseLocation? location;
  final bool isActive;

  const CreateWarehouseRequested({
    required this.name,
    this.location,
    required this.isActive,
  });

  @override
  List<Object?> get props => [name, location, isActive];
}

class UpdateWarehouseRequested extends WarehouseEvent {
  final String id;
  final String name;
  final WarehouseLocation? location;
  final bool isActive;

  const UpdateWarehouseRequested({
    required this.id,
    required this.name,
    this.location,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, name, location, isActive];
}

class DeleteWarehouseRequested extends WarehouseEvent {
  final String id;

  const DeleteWarehouseRequested({required this.id});

  @override
  List<Object?> get props => [id];
}
