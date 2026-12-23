import 'package:pacak/core/data/supabase_crud_datasource.dart';
import 'package:pacak/features/warehouse/data/models/warehouse_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class WarehouseRemoteDatasource {
  String get currentUserId;
  Future<List<WarehouseModel>> getWarehouses();
  Future<WarehouseModel> getWarehouseById(String id);
  Future<WarehouseModel> createWarehouse(Map<String, dynamic> payload);
  Future<WarehouseModel> updateWarehouse(
    String id,
    Map<String, dynamic> payload,
  );
  Future<void> deleteWarehouse(String id);
}

class WarehouseRemoteDataSourceImpl implements WarehouseRemoteDatasource {
  final SupabaseCrudDataSource<WarehouseModel> _crud;

  WarehouseRemoteDataSourceImpl({required SupabaseClient supabaseClient})
      : _crud = SupabaseCrudDataSource<WarehouseModel>(
          supabaseClient: supabaseClient,
          tableName: 'warehouses',
          fromJson: WarehouseModel.fromSupabase,
        );

  @override
  String get currentUserId => _crud.requireUserId();

  @override
  Future<List<WarehouseModel>> getWarehouses() => _crud.getAll();

  @override
  Future<WarehouseModel> getWarehouseById(String id) => _crud.getById(id);

  @override
  Future<WarehouseModel> createWarehouse(Map<String, dynamic> payload) =>
      _crud.create(payload);

  @override
  Future<WarehouseModel> updateWarehouse(
    String id,
    Map<String, dynamic> payload,
  ) =>
      _crud.update(id, payload);

  @override
  Future<void> deleteWarehouse(String id) => _crud.delete(id);
}
