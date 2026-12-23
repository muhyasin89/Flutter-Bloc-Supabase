import 'package:pacak/core/data/supabase_crud_datasource.dart';
import 'package:pacak/features/category/data/models/category_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class CategoryRemoteDatasource {
  String get currentUserId;
  Future<List<CategoryModel>> getCategories();
  Future<CategoryModel> getCategoryById(String id);
  Future<CategoryModel> createCategory(Map<String, dynamic> payload);
  Future<CategoryModel> updateCategory(String id, Map<String, dynamic> payload);
  Future<void> deleteCategory(String id);
}

class CategoryRemoteDataSourceImpl implements CategoryRemoteDatasource {
  final SupabaseCrudDataSource<CategoryModel> _crud;

  CategoryRemoteDataSourceImpl({required SupabaseClient supabaseClient})
      : _crud = SupabaseCrudDataSource<CategoryModel>(
          supabaseClient: supabaseClient,
          tableName: 'categories',
          fromJson: CategoryModel.fromSupabase,
        );

  @override
  String get currentUserId => _crud.requireUserId();

  @override
  Future<List<CategoryModel>> getCategories() => _crud.getAll();

  @override
  Future<CategoryModel> getCategoryById(String id) => _crud.getById(id);

  @override
  Future<CategoryModel> createCategory(Map<String, dynamic> payload) =>
      _crud.create(payload);

  @override
  Future<CategoryModel> updateCategory(
    String id,
    Map<String, dynamic> payload,
  ) =>
      _crud.update(id, payload);

  @override
  Future<void> deleteCategory(String id) => _crud.delete(id);
}
