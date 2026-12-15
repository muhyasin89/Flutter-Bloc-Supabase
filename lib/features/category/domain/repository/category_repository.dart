import 'package:dartz/dartz.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/features/category/domain/entity/category_entity.dart';

abstract class CategoryRepository {
  Future<Either<Failure, List<CategoryEntity>>> getCategories();

  Future<Either<Failure, CategoryEntity>> getCategoryById(String id);

  Future<Either<Failure, CategoryEntity>> createCategory({
    required String name,
    required String description,
    int? parentID,
  });

  Future<Either<Failure, CategoryEntity>> updateCategory({
    required String id,
    required String name,
    required String description,
    int? parentID,
  });

  Future<Either<Failure, void>> deleteCategory(String id);
}
