import 'package:dartz/dartz.dart';
import 'package:pacak/core/data/repository_guard.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/features/category/data/datasources/category_remote_datasource.dart';
import 'package:pacak/features/category/domain/entity/category_entity.dart';
import 'package:pacak/features/category/domain/repository/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDatasource remoteDataSource;

  CategoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() {
    return guardServerCall(() => remoteDataSource.getCategories());
  }

  @override
  Future<Either<Failure, CategoryEntity>> getCategoryById(String id) {
    return guardServerCall(() => remoteDataSource.getCategoryById(id));
  }

  @override
  Future<Either<Failure, CategoryEntity>> createCategory({
    required String name,
    required String description,
    int? parentID,
  }) {
    final now = DateTime.now().toUtc().toIso8601String();
    return guardServerCall(
      () => remoteDataSource.createCategory({
        'name': name,
        'description': description,
        'parent_id': parentID,
        'created_at': now,
        'updated_at': now,
        'user_id': remoteDataSource.currentUserId,
      }),
    );
  }

  @override
  Future<Either<Failure, CategoryEntity>> updateCategory({
    required String id,
    required String name,
    required String description,
    int? parentID,
  }) {
    return guardServerCall(
      () => remoteDataSource.updateCategory(id, {
        'name': name,
        'description': description,
        'parent_id': parentID,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }),
    );
  }

  @override
  Future<Either<Failure, void>> deleteCategory(String id) {
    return guardServerCall(() => remoteDataSource.deleteCategory(id));
  }
}
