import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/category/domain/usecase/category_usecase.dart';
import 'package:pacak/features/category/presentation/bloc/category_event.dart';
import 'package:pacak/features/category/presentation/bloc/category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final GetCategoriesUsecase getCategoriesUsecase;
  final CreateCategoryUsecase createCategoryUsecase;
  final UpdateCategoryUsecase updateCategoryUsecase;
  final DeleteCategoryUsecase deleteCategoryUsecase;

  CategoryBloc({
    required this.getCategoriesUsecase,
    required this.createCategoryUsecase,
    required this.updateCategoryUsecase,
    required this.deleteCategoryUsecase,
  }) : super(const CategoryInitial()) {
    on<LoadCategoriesRequested>(_onLoadCategories);
    on<CreateCategoryRequested>(_onCreateCategory);
    on<UpdateCategoryRequested>(_onUpdateCategory);
    on<DeleteCategoryRequested>(_onDeleteCategory);
  }

  FutureOr<void> _onLoadCategories(
    LoadCategoriesRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    await _reloadCategories(emit);
  }

  FutureOr<void> _onCreateCategory(
    CreateCategoryRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    final result = await createCategoryUsecase(
      CreateCategoryParams(
        name: event.name,
        description: event.description,
        parentID: event.parentID,
      ),
    );

    await result.fold(
      (failure) async => emit(CategoryError(message: failure.message)),
      (_) => _reloadCategories(emit, successMessage: 'Category created'),
    );
  }

  FutureOr<void> _onUpdateCategory(
    UpdateCategoryRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    final result = await updateCategoryUsecase(
      UpdateCategoryParams(
        id: event.id,
        name: event.name,
        description: event.description,
        parentID: event.parentID,
      ),
    );

    await result.fold(
      (failure) async => emit(CategoryError(message: failure.message)),
      (_) => _reloadCategories(emit, successMessage: 'Category updated'),
    );
  }

  FutureOr<void> _onDeleteCategory(
    DeleteCategoryRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    final result = await deleteCategoryUsecase(event.id);

    await result.fold(
      (failure) async => emit(CategoryError(message: failure.message)),
      (_) => _reloadCategories(emit, successMessage: 'Category deleted'),
    );
  }

  Future<void> _reloadCategories(
    Emitter<CategoryState> emit, {
    String? successMessage,
  }) async {
    final result = await getCategoriesUsecase(NoParams());
    result.fold(
      (failure) => emit(CategoryError(message: failure.message)),
      (categories) => emit(
        CategoryLoaded(categories: categories, message: successMessage),
      ),
    );
  }
}
