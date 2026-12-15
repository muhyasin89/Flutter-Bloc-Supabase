import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/product/domain/entity/product_entity.dart';
import 'package:pacak/features/product/domain/repository/product_repository.dart';

class GetProductsUsecase implements Usecase<List<ProductEntity>, NoParams> {
  final ProductRepository repository;

  GetProductsUsecase({required this.repository});

  @override
  Future<Either<Failure, List<ProductEntity>>> call(NoParams params) {
    return repository.getProducts();
  }
}

class GetProductByIdUsecase implements Usecase<ProductEntity, String> {
  final ProductRepository repository;

  GetProductByIdUsecase({required this.repository});

  @override
  Future<Either<Failure, ProductEntity>> call(String id) {
    return repository.getProductById(id);
  }
}

class CreateProductUsecase
    implements Usecase<ProductEntity, CreateProductParams> {
  final ProductRepository repository;

  CreateProductUsecase({required this.repository});

  @override
  Future<Either<Failure, ProductEntity>> call(CreateProductParams params) {
    return repository.createProduct(
      sku: params.sku,
      name: params.name,
      description: params.description,
      categoryID: params.categoryID,
      unitOfMeasure: params.unitOfMeasure,
      costPrice: params.costPrice,
      sellingPrice: params.sellingPrice,
      isActive: params.isActive,
    );
  }
}

class CreateProductParams extends Equatable {
  final String sku;
  final String name;
  final String description;
  final String categoryID;
  final String unitOfMeasure;
  final int costPrice;
  final int sellingPrice;
  final bool isActive;

  const CreateProductParams({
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

class UpdateProductUsecase
    implements Usecase<ProductEntity, UpdateProductParams> {
  final ProductRepository repository;

  UpdateProductUsecase({required this.repository});

  @override
  Future<Either<Failure, ProductEntity>> call(UpdateProductParams params) {
    return repository.updateProduct(
      id: params.id,
      sku: params.sku,
      name: params.name,
      description: params.description,
      categoryID: params.categoryID,
      unitOfMeasure: params.unitOfMeasure,
      costPrice: params.costPrice,
      sellingPrice: params.sellingPrice,
      isActive: params.isActive,
    );
  }
}

class UpdateProductParams extends Equatable {
  final String id;
  final String sku;
  final String name;
  final String description;
  final String categoryID;
  final String unitOfMeasure;
  final int costPrice;
  final int sellingPrice;
  final bool isActive;

  const UpdateProductParams({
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

class DeleteProductUsecase implements Usecase<void, String> {
  final ProductRepository repository;

  DeleteProductUsecase({required this.repository});

  @override
  Future<Either<Failure, void>> call(String id) {
    return repository.deleteProduct(id);
  }
}
