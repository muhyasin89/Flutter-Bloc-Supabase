import 'package:equatable/equatable.dart';

class InventoryEntity extends Equatable {
  final String id;
  final String? userId;
  final int productId;
  final int warehouseId;
  final String? qualityOnHand;
  final String? qualityReserve;
  final String? reorderLevel;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const InventoryEntity({
    required this.id,
    this.userId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.productId,
    required this.warehouseId,
    this.qualityOnHand,
    this.qualityReserve,
    this.reorderLevel,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        productId,
        warehouseId,
        qualityOnHand,
        qualityReserve,
        reorderLevel,
        createdAt,
        updatedAt,
        deletedAt,
      ];
}
