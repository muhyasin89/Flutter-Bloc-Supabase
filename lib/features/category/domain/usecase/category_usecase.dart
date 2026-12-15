import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/category/domain/entity/category_entity.dart';
import 'package:pacak/features/category/domain/repository/category_repository.dart';

class GetCategoriesUsecase implements Usecase<List<CategoryEntity>, NoParams> {
  final CategoryRepository repository;

  GetCategoriesUsecase({required this.repository});

  @override
  Future<Either<Failure, List<CategoryEntity>>> call(NoParams params) {
    return repository.getCategories();
  }
}

class GetCategoryByIdUsecase implements Usecase<CategoryEntity, String> {
  final CategoryRepository repository;

  GetCategoryByIdUsecase({required this.repository});

  @override
  Future<Either<Failure, CategoryEntity>> call(String id) {
    return repository.getCategoryById(id);
  }
}

class CreateCategoryUsecase
    implements Usecase<CategoryEntity, CreateCategoryParams> {
  final CategoryRepository repository;

  CreateCategoryUsecase({required this.repository});

  @override
  Future<Either<Failure, CategoryEntity>> call(CreateCategoryParams params) {
    return repository.createCategory(
      name: params.name,
      description: params.description,
      parentID: params.parentID,
    );
  }
}

class CreateCategoryParams extends Equatable {
  final String name;
  final String description;
  final int? parentID;

  const CreateCategoryParams({
    required this.name,
    required this.description,
    this.parentID,
  });

  @override
  List<Object?> get props => [name, description, parentID];
}

class UpdateCategoryUsecase
    implements Usecase<CategoryEntity, UpdateCategoryParams> {
  final CategoryRepository repository;

  UpdateCategoryUsecase({required this.repository});

  @override
  Future<Either<Failure, CategoryEntity>> call(UpdateCategoryParams params) {
    return repository.updateCategory(
      id: params.id,
      name: params.name,
      description: params.description,
      parentID: params.parentID,
    );
  }
}

class UpdateCategoryParams extends Equatable {
  final String id;
  final String name;
  final String description;
  final int? parentID;

  const UpdateCategoryParams({
    required this.id,
    required this.name,
    required this.description,
    this.parentID,
  });

  @override
  List<Object?> get props => [id, name, description, parentID];
}

class DeleteCategoryUsecase implements Usecase<void, String> {
  final CategoryRepository repository;

  DeleteCategoryUsecase({required this.repository});

  @override
  Future<Either<Failure, void>> call(String id) {
    return repository.deleteCategory(id);
  }
}
