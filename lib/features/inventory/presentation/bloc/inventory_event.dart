import 'package:equatable/equatable.dart';

abstract class InventoryEvent extends Equatable {
  const InventoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadInventoryRequested extends InventoryEvent {
  const LoadInventoryRequested();
}

class CreateInventoryRequested extends InventoryEvent {
  final int productId;
  final int warehouseId;
  final String? qualityOnHand;
  final String? qualityReserve;
  final String? reorderLevel;

  const CreateInventoryRequested({
    required this.productId,
    required this.warehouseId,
    this.qualityOnHand,
    this.qualityReserve,
    this.reorderLevel,
  });

  @override
  List<Object?> get props => [
        productId,
        warehouseId,
        qualityOnHand,
        qualityReserve,
        reorderLevel,
      ];
}

class UpdateInventoryRequested extends InventoryEvent {
  final String id;
  final int productId;
  final int warehouseId;
  final String? qualityOnHand;
  final String? qualityReserve;
  final String? reorderLevel;

  const UpdateInventoryRequested({
    required this.id,
    required this.productId,
    required this.warehouseId,
    this.qualityOnHand,
    this.qualityReserve,
    this.reorderLevel,
  });

  @override
  List<Object?> get props => [
        id,
        productId,
        warehouseId,
        qualityOnHand,
        qualityReserve,
        reorderLevel,
      ];
}

class DeleteInventoryRequested extends InventoryEvent {
  final String id;

  const DeleteInventoryRequested({required this.id});

  @override
  List<Object?> get props => [id];
}
