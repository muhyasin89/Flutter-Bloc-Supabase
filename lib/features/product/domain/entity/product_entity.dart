import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String id;
  final String? userId;
  final String sku;
  final String name;
  final String description;
  final String categoryID;
  final String unitOfMeasure;
  final int costPrice;
  final int sellingPrice;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const ProductEntity({
    required this.id,
    this.userId,
    required this.sku,
    required this.description,
    required this.name,
    required this.categoryID,
    required this.unitOfMeasure,
    required this.costPrice,
    required this.sellingPrice,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        sku,
        description,
        name,
        categoryID,
        unitOfMeasure,
        costPrice,
        sellingPrice,
        isActive,
        createdAt,
        updatedAt,
        deletedAt,
      ];
}
