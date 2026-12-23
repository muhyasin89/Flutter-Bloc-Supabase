import 'package:pacak/core/utils/date_parser.dart';
import 'package:pacak/features/category/domain/entity/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    super.userId,
    required super.name,
    required super.description,
    super.parentID,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
  });

  factory CategoryModel.fromSupabase(Map<String, dynamic> row) {
    return CategoryModel.fromJson(row);
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'].toString(),
      userId: json['user_id']?.toString(),
      name: (json['name'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      parentID: (json['parent_id'] ?? json['parentId']) as int?,
      createdAt: DateParser.parse(json['created_at'] ?? json['createdAt']),
      updatedAt: DateParser.parse(json['updated_at'] ?? json['updatedAt']),
      deletedAt: DateParser.parseNullable(json['deleted_at'] ?? json['deletedAt']),
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    return {
      if (includeId && id.isNotEmpty) 'id': id,
      if (userId != null) 'user_id': userId,
      'name': name,
      'description': description,
      'parent_id': parentID,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      if (deletedAt != null) 'deleted_at': deletedAt!.toUtc().toIso8601String(),
    };
  }

  CategoryModel copyWith({
    String? name,
    String? description,
    int? parentID,
    bool clearParentID = false,
    DateTime? deletedAt,
  }) {
    return CategoryModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      parentID: clearParentID ? null : (parentID ?? this.parentID),
      createdAt: createdAt,
      updatedAt: DateTime.now().toUtc(),
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
