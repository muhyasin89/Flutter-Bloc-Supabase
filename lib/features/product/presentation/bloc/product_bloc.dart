import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/product/domain/usecase/product_usecase.dart';
import 'package:pacak/features/product/presentation/bloc/product_event.dart';
import 'package:pacak/features/product/presentation/bloc/product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProductsUsecase getProductsUsecase;
  final CreateProductUsecase createProductUsecase;
  final UpdateProductUsecase updateProductUsecase;
  final DeleteProductUsecase deleteProductUsecase;

  ProductBloc({
    required this.getProductsUsecase,
    required this.createProductUsecase,
    required this.updateProductUsecase,
    required this.deleteProductUsecase,
  }) : super(const ProductInitial()) {
    on<LoadProductsRequested>(_onLoadProducts);
    on<CreateProductRequested>(_onCreateProduct);
    on<UpdateProductRequested>(_onUpdateProduct);
    on<DeleteProductRequested>(_onDeleteProduct);
  }

  FutureOr<void> _onLoadProducts(
    LoadProductsRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    await _reloadProducts(emit);
  }

  FutureOr<void> _onCreateProduct(
    CreateProductRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    final result = await createProductUsecase(
      CreateProductParams(
        sku: event.sku,
        name: event.name,
        description: event.description,
        categoryID: event.categoryID,
        unitOfMeasure: event.unitOfMeasure,
        costPrice: event.costPrice,
        sellingPrice: event.sellingPrice,
        isActive: event.isActive,
      ),
    );

    await result.fold(
      (failure) async => emit(ProductError(message: failure.message)),
      (_) => _reloadProducts(emit, successMessage: 'Product created'),
    );
  }

  FutureOr<void> _onUpdateProduct(
    UpdateProductRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    final result = await updateProductUsecase(
      UpdateProductParams(
        id: event.id,
        sku: event.sku,
        name: event.name,
        description: event.description,
        categoryID: event.categoryID,
        unitOfMeasure: event.unitOfMeasure,
        costPrice: event.costPrice,
        sellingPrice: event.sellingPrice,
        isActive: event.isActive,
      ),
    );

    await result.fold(
      (failure) async => emit(ProductError(message: failure.message)),
      (_) => _reloadProducts(emit, successMessage: 'Product updated'),
    );
  }

  FutureOr<void> _onDeleteProduct(
    DeleteProductRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    final result = await deleteProductUsecase(event.id);

    await result.fold(
      (failure) async => emit(ProductError(message: failure.message)),
      (_) => _reloadProducts(emit, successMessage: 'Product deleted'),
    );
  }

  Future<void> _reloadProducts(
    Emitter<ProductState> emit, {
    String? successMessage,
  }) async {
    final result = await getProductsUsecase(NoParams());
    result.fold(
      (failure) => emit(ProductError(message: failure.message)),
      (products) => emit(
        ProductLoaded(products: products, message: successMessage),
      ),
    );
  }
}
