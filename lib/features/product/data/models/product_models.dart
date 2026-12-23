import 'package:pacak/core/utils/date_parser.dart';
import 'package:pacak/features/product/domain/entity/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    super.userId,
    required super.sku,
    required super.name,
    required super.description,
    required super.categoryID,
    required super.unitOfMeasure,
    required super.costPrice,
    required super.sellingPrice,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
  });

  factory ProductModel.fromSupabase(Map<String, dynamic> row) {
    return ProductModel.fromJson(row);
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'].toString(),
      userId: json['user_id']?.toString(),
      sku: (json['sku'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      categoryID: (json['category_id'] ?? '').toString(),
      unitOfMeasure: (json['unit_of_measure'] as String?) ?? '',
      costPrice: ((json['cost_price'] ?? 0) as num).toInt(),
      sellingPrice: ((json['selling_price'] ?? 0) as num).toInt(),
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
      'sku': sku,
      'name': name,
      'description': description,
      'category_id': categoryID,
      'unit_of_measure': unitOfMeasure,
      'cost_price': costPrice,
      'selling_price': sellingPrice,
      'is_active': isActive,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      if (deletedAt != null) 'deleted_at': deletedAt!.toUtc().toIso8601String(),
    };
  }

  ProductModel copyWith({
    String? name,
    String? sku,
    String? description,
    String? categoryID,
    String? unitOfMeasure,
    int? costPrice,
    int? sellingPrice,
    bool? isActive,
    DateTime? deletedAt,
  }) {
    return ProductModel(
      id: id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryID: categoryID ?? this.categoryID,
      unitOfMeasure: unitOfMeasure ?? this.unitOfMeasure,
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: DateTime.now().toUtc(),
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
