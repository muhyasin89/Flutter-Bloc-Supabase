import 'package:dartz/dartz.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/features/product/domain/entity/product_entity.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<ProductEntity>>> getProducts();

  Future<Either<Failure, ProductEntity>> getProductById(String id);

  Future<Either<Failure, ProductEntity>> createProduct({
    required String sku,
    required String name,
    required String description,
    required String categoryID,
    required String unitOfMeasure,
    required int costPrice,
    required int sellingPrice,
    required bool isActive,
  });

  Future<Either<Failure, ProductEntity>> updateProduct({
    required String id,
    required String sku,
    required String name,
    required String description,
    required String categoryID,
    required String unitOfMeasure,
    required int costPrice,
    required int sellingPrice,
    required bool isActive,
  });

  Future<Either<Failure, void>> deleteProduct(String id);
}
