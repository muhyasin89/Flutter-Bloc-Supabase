import 'package:pacak/core/utils/date_parser.dart';
import 'package:pacak/features/inventory/domain/entity/inventory_entity.dart';

class InventoryModel extends InventoryEntity {
  const InventoryModel({
    required super.id,
    super.userId,
    required super.productId,
    required super.warehouseId,
    super.qualityOnHand,
    super.qualityReserve,
    super.reorderLevel,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
  });

  factory InventoryModel.fromSupabase(Map<String, dynamic> row) {
    return InventoryModel.fromJson(row);
  }

  factory InventoryModel.fromJson(Map<String, dynamic> json) {
    return InventoryModel(
      id: json['id'].toString(),
      userId: json['user_id']?.toString(),
      productId: (json['product_id'] as num).toInt(),
      warehouseId: (json['warehouse_id'] as num).toInt(),
      qualityOnHand: json['quality_on_hand']?.toString(),
      qualityReserve: json['quality_reserve']?.toString(),
      reorderLevel: json['reorder_level']?.toString(),
      createdAt: DateParser.parse(json['created_at']),
      updatedAt: DateParser.parse(json['updated_at']),
      deletedAt: DateParser.parseNullable(json['deleted_at']),
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    return {
      if (includeId && id.isNotEmpty) 'id': id,
      if (userId != null) 'user_id': userId,
      'product_id': productId,
      'warehouse_id': warehouseId,
      'quality_on_hand': qualityOnHand,
      'quality_reserve': qualityReserve,
      'reorder_level': reorderLevel,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      if (deletedAt != null) 'deleted_at': deletedAt!.toUtc().toIso8601String(),
    };
  }

  InventoryModel copyWith({
    int? productId,
    int? warehouseId,
    String? qualityOnHand,
    String? qualityReserve,
    String? reorderLevel,
    DateTime? deletedAt,
  }) {
    return InventoryModel(
      id: id,
      productId: productId ?? this.productId,
      warehouseId: warehouseId ?? this.warehouseId,
      qualityOnHand: qualityOnHand ?? this.qualityOnHand,
      qualityReserve: qualityReserve ?? this.qualityReserve,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      createdAt: createdAt,
      updatedAt: DateTime.now().toUtc(),
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
