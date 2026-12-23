import 'package:pacak/core/data/supabase_crud_datasource.dart';
import 'package:pacak/features/product/data/models/product_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class ProductRemoteDatasource {
  String get currentUserId;
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> getProductById(String id);
  Future<ProductModel> createProduct(Map<String, dynamic> payload);
  Future<ProductModel> updateProduct(String id, Map<String, dynamic> payload);
  Future<void> deleteProduct(String id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDatasource {
  final SupabaseCrudDataSource<ProductModel> _crud;

  ProductRemoteDataSourceImpl({required SupabaseClient supabaseClient})
      : _crud = SupabaseCrudDataSource<ProductModel>(
          supabaseClient: supabaseClient,
          tableName: 'products',
          fromJson: ProductModel.fromSupabase,
        );

  @override
  String get currentUserId => _crud.requireUserId();

  @override
  Future<List<ProductModel>> getProducts() => _crud.getAll();

  @override
  Future<ProductModel> getProductById(String id) => _crud.getById(id);

  @override
  Future<ProductModel> createProduct(Map<String, dynamic> payload) =>
      _crud.create(payload);

  @override
  Future<ProductModel> updateProduct(
    String id,
    Map<String, dynamic> payload,
  ) =>
      _crud.update(id, payload);

  @override
  Future<void> deleteProduct(String id) => _crud.delete(id);
}
