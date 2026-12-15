import 'package:pacak/core/utils/date_parser.dart';
import '../../domain/entity/warehouse_entity.dart';

class WarehouseModel extends WarehouseEntity {
  const WarehouseModel({
    required super.id,
    super.name,
    super.location,
    required super.createdAt,
    required super.updatedAt,
    required super.isActive,
    super.deletedAt,
  });

  factory WarehouseModel.fromSupabase(Map<String, dynamic> row) {
    return WarehouseModel.fromJson(row);
  }

  factory WarehouseModel.fromJson(Map<String, dynamic> json) {
    return WarehouseModel(
      id: json['id'].toString(),
      name: json['name'] as String?,
      location: json['location'] as String?,
      isActive: (json['is_active'] as bool?) ?? true,
      createdAt: DateParser.parse(json['created_at']),
      updatedAt: DateParser.parse(json['updated_at']),
      deletedAt: DateParser.parseNullable(json['deleted_at']),
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    return {
      if (includeId && id.isNotEmpty) 'id': id,
      'name': name,
      'location': location,
      'is_active': isActive,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      if (deletedAt != null) 'deleted_at': deletedAt!.toUtc().toIso8601String(),
    };
  }

  WarehouseModel copyWith({
    String? name,
    String? location,
    bool? isActive,
    DateTime? deletedAt,
  }) {
    return WarehouseModel(
      id: id,
      name: name ?? this.name,
      location: location ?? this.location,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: DateTime.now().toUtc(),
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
