import 'package:dartz/dartz.dart';
import 'package:pacak/core/data/repository_guard.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/features/product/data/datasources/product_remote_datasource.dart';
import 'package:pacak/features/product/domain/entity/product_entity.dart';
import 'package:pacak/features/product/domain/repository/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDatasource remoteDataSource;

  ProductRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts() {
    return guardServerCall(() => remoteDataSource.getProducts());
  }

  @override
  Future<Either<Failure, ProductEntity>> getProductById(String id) {
    return guardServerCall(() => remoteDataSource.getProductById(id));
  }

  @override
  Future<Either<Failure, ProductEntity>> createProduct({
    required String sku,
    required String name,
    required String description,
    required String categoryID,
    required String unitOfMeasure,
    required int costPrice,
    required int sellingPrice,
    required bool isActive,
  }) {
    final now = DateTime.now().toUtc().toIso8601String();
    return guardServerCall(
      () => remoteDataSource.createProduct({
        'sku': sku,
        'name': name,
        'description': description,
        'category_id': categoryID,
        'unit_of_measure': unitOfMeasure,
        'cost_price': costPrice,
        'selling_price': sellingPrice,
        'is_active': isActive,
        'created_at': now,
        'updated_at': now,
        'user_id': remoteDataSource.currentUserId,
      }),
    );
  }

  @override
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
  }) {
    return guardServerCall(
      () => remoteDataSource.updateProduct(id, {
        'sku': sku,
        'name': name,
        'description': description,
        'category_id': categoryID,
        'unit_of_measure': unitOfMeasure,
        'cost_price': costPrice,
        'selling_price': sellingPrice,
        'is_active': isActive,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }),
    );
  }

  @override
  Future<Either<Failure, void>> deleteProduct(String id) {
    return guardServerCall(() => remoteDataSource.deleteProduct(id));
  }
}
