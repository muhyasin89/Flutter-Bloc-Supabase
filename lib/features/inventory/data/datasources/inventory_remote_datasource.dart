import 'package:pacak/core/data/supabase_crud_datasource.dart';
import 'package:pacak/features/inventory/data/models/inventory_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class InventoryRemoteDatasource {
  String get currentUserId;
  Future<List<InventoryModel>> getInventoryItems();
  Future<InventoryModel> getInventoryById(String id);
  Future<InventoryModel> createInventory(Map<String, dynamic> payload);
  Future<InventoryModel> updateInventory(
    String id,
    Map<String, dynamic> payload,
  );
  Future<void> deleteInventory(String id);
}

class InventoryRemoteDataSourceImpl implements InventoryRemoteDatasource {
  final SupabaseCrudDataSource<InventoryModel> _crud;

  InventoryRemoteDataSourceImpl({required SupabaseClient supabaseClient})
      : _crud = SupabaseCrudDataSource<InventoryModel>(
          supabaseClient: supabaseClient,
          tableName: 'inventory',
          fromJson: InventoryModel.fromSupabase,
        );

  @override
  String get currentUserId => _crud.requireUserId();

  @override
  Future<List<InventoryModel>> getInventoryItems() => _crud.getAll();

  @override
  Future<InventoryModel> getInventoryById(String id) => _crud.getById(id);

  @override
  Future<InventoryModel> createInventory(Map<String, dynamic> payload) =>
      _crud.create(payload);

  @override
  Future<InventoryModel> updateInventory(
    String id,
    Map<String, dynamic> payload,
  ) =>
      _crud.update(id, payload);

  @override
  Future<void> deleteInventory(String id) => _crud.delete(id);
}
