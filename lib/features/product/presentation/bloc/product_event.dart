import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

class LoadProductsRequested extends ProductEvent {
  const LoadProductsRequested();
}

class CreateProductRequested extends ProductEvent {
  final String sku;
  final String name;
  final String description;
  final String categoryID;
  final String unitOfMeasure;
  final int costPrice;
  final int sellingPrice;
  final bool isActive;

  const CreateProductRequested({
    required this.sku,
    required this.name,
    required this.description,
    required this.categoryID,
    required this.unitOfMeasure,
    required this.costPrice,
    required this.sellingPrice,
    required this.isActive,
  });

  @override
  List<Object?> get props => [
        sku,
        name,
        description,
        categoryID,
        unitOfMeasure,
        costPrice,
        sellingPrice,
        isActive,
      ];
}

class UpdateProductRequested extends ProductEvent {
  final String id;
  final String sku;
  final String name;
  final String description;
  final String categoryID;
  final String unitOfMeasure;
  final int costPrice;
  final int sellingPrice;
  final bool isActive;

  const UpdateProductRequested({
    required this.id,
    required this.sku,
    required this.name,
    required this.description,
    required this.categoryID,
    required this.unitOfMeasure,
    required this.costPrice,
    required this.sellingPrice,
    required this.isActive,
  });

  @override
  List<Object?> get props => [
        id,
        sku,
        name,
        description,
        categoryID,
        unitOfMeasure,
        costPrice,
        sellingPrice,
        isActive,
      ];
}

class DeleteProductRequested extends ProductEvent {
  final String id;

  const DeleteProductRequested({required this.id});

  @override
  List<Object?> get props => [id];
}
