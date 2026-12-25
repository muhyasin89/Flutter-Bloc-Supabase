import 'package:drift/drift.dart';
import 'package:pacak/core/database/app_database.dart';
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
    super.serverVersion = 0,
    super.isDeleted = false,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
  });

  factory InventoryModel.fromEntity(InventoryEntity entity) {
    return InventoryModel(
      id: entity.id,
      userId: entity.userId,
      productId: entity.productId,
      warehouseId: entity.warehouseId,
      qualityOnHand: entity.qualityOnHand,
      qualityReserve: entity.qualityReserve,
      reorderLevel: entity.reorderLevel,
      serverVersion: entity.serverVersion,
      isDeleted: entity.isDeleted,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      deletedAt: entity.deletedAt,
    );
  }

  factory InventoryModel.fromDrift(InventoryItem row) {
    return InventoryModel(
      id: row.id,
      userId: row.userId,
      productId: row.productId,
      warehouseId: row.warehouseId,
      qualityOnHand: row.qualityOnHand,
      qualityReserve: row.qualityReserve,
      reorderLevel: row.reorderLevel,
      serverVersion: row.serverVersion,
      isDeleted: row.isDeleted,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
  }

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
      serverVersion:
          ((json['server_version'] ?? json['serverVersion'] ?? 0) as num)
              .toInt(),
      isDeleted:
          (json['is_deleted'] ?? json['isDeleted'] ?? false) as bool,
      createdAt: DateParser.parse(json['created_at'] ?? json['createdAt']),
      updatedAt: DateParser.parse(json['updated_at'] ?? json['updatedAt']),
      deletedAt:
          DateParser.parseNullable(json['deleted_at'] ?? json['deletedAt']),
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
      'server_version': serverVersion,
      'is_deleted': isDeleted,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'deleted_at': deletedAt?.toUtc().toIso8601String(),
    };
  }

  InventoryItemsCompanion toDriftCompanion() {
    return InventoryItemsCompanion(
      id: Value(id),
      userId: Value(userId),
      productId: Value(productId),
      warehouseId: Value(warehouseId),
      qualityOnHand: Value(qualityOnHand),
      qualityReserve: Value(qualityReserve),
      reorderLevel: Value(reorderLevel),
      serverVersion: Value(serverVersion),
      isDeleted: Value(isDeleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }

  InventoryModel copyWith({
    String? userId,
    int? productId,
    int? warehouseId,
    String? qualityOnHand,
    String? qualityReserve,
    String? reorderLevel,
    int? serverVersion,
    bool? isDeleted,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return InventoryModel(
      id: id,
      userId: userId ?? this.userId,
      productId: productId ?? this.productId,
      warehouseId: warehouseId ?? this.warehouseId,
      qualityOnHand: qualityOnHand ?? this.qualityOnHand,
      qualityReserve: qualityReserve ?? this.qualityReserve,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      serverVersion: serverVersion ?? this.serverVersion,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now().toUtc(),
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
