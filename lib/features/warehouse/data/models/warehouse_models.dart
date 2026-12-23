import 'dart:convert';

import 'package:pacak/core/utils/date_parser.dart';
import '../../domain/entity/warehouse_entity.dart';

class WarehouseModel extends WarehouseEntity {
  const WarehouseModel({
    required super.id,
    super.userId,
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
      userId: json['user_id']?.toString(),
      name: json['name'] as String?,
      location: _parseLocation(json['location']),
      isActive: (json['is_active'] as bool?) ?? true,
      createdAt: DateParser.parse(json['created_at']),
      updatedAt: DateParser.parse(json['updated_at']),
      deletedAt: DateParser.parseNullable(json['deleted_at']),
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    return {
      if (includeId && id.isNotEmpty) 'id': id,
      if (userId != null) 'user_id': userId,
      'name': name,
      'location': location?.toJson(),
      'is_active': isActive,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      if (deletedAt != null) 'deleted_at': deletedAt!.toUtc().toIso8601String(),
    };
  }

  WarehouseModel copyWith({
    String? userId,
    String? name,
    WarehouseLocation? location,
    bool? isActive,
    DateTime? deletedAt,
  }) {
    return WarehouseModel(
      id: id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      location: location ?? this.location,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: DateTime.now().toUtc(),
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  static WarehouseLocation? _parseLocation(dynamic value) {
    if (value == null) return null;

    Map<String, dynamic>? map;
    if (value is Map) {
      map = Map<String, dynamic>.from(value);
    } else if (value is String && value.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map) {
          map = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        return null;
      }
    }

    if (map == null) return null;
    final long = (map['long'] as num?)?.toDouble();
    final lat = (map['lat'] as num?)?.toDouble();
    if (long == null || lat == null) return null;

    return WarehouseLocation(long: long, lat: lat);
  }
}
