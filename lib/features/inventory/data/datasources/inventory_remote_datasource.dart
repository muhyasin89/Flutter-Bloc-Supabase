import 'package:pacak/core/error/exceptions.dart';
import 'package:pacak/features/inventory/data/models/inventory_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class InventoryRemoteDatasource {
  String? get currentUserId;

  Future<List<InventoryModel>> fetchRemoteItems();

  Future<InventoryModel> pushCreate({
    required String operationId,
    required Map<String, dynamic> payload,
  });

  Future<InventoryModel> pushUpdate({
    required String operationId,
    required String id,
    required int expectedServerVersion,
    required Map<String, dynamic> payload,
  });

  Future<InventoryModel> pushDelete({
    required String operationId,
    required String id,
    required int expectedServerVersion,
    required Map<String, dynamic> payload,
  });
}

class InventoryRemoteDataSourceImpl implements InventoryRemoteDatasource {
  final SupabaseClient supabaseClient;
  static const String _tableName = 'inventory';

  InventoryRemoteDataSourceImpl({required this.supabaseClient});

  @override
  String? get currentUserId => supabaseClient.auth.currentUser?.id;

  @override
  Future<List<InventoryModel>> fetchRemoteItems() async {
    try {
      final rows = await supabaseClient
          .from(_tableName)
          .select()
          .order('created_at', ascending: false);

      return rows
          .map((row) => InventoryModel.fromSupabase(Map<String, dynamic>.from(row)))
          .toList();
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<InventoryModel> pushCreate({
    required String operationId,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final body = {
        ...payload,
        'server_version': 1,
        'is_deleted': false,
        if (currentUserId != null) 'user_id': payload['user_id'] ?? currentUserId,
      };

      final row = await supabaseClient
          .from(_tableName)
          .insert(body)
          .select()
          .single();

      return InventoryModel.fromSupabase(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      // Idempotent retry: if CREATE already succeeded previously, return the server row.
      if (e.code == '23505' && payload['id'] != null) {
        final existing = await supabaseClient
            .from(_tableName)
            .select()
            .eq('id', payload['id'].toString())
            .maybeSingle();
        if (existing != null) {
          return InventoryModel.fromSupabase(Map<String, dynamic>.from(existing));
        }
      }
      throw _mapPostgrestException(e);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<InventoryModel> pushUpdate({
    required String operationId,
    required String id,
    required int expectedServerVersion,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final updateBody = {
        'product_id': payload['product_id'],
        'warehouse_id': payload['warehouse_id'],
        'quality_on_hand': payload['quality_on_hand'],
        'quality_reserve': payload['quality_reserve'],
        'reorder_level': payload['reorder_level'],
        'updated_at': payload['updated_at'],
        'server_version': expectedServerVersion + 1,
      };

      final updated = await supabaseClient
          .from(_tableName)
          .update(updateBody)
          .eq('id', id)
          .eq('server_version', expectedServerVersion)
          .select()
          .maybeSingle();

      if (updated != null) {
        return InventoryModel.fromSupabase(Map<String, dynamic>.from(updated));
      }

      return await _handleVersionMismatchOrMissing(id);
    } on SyncConflictException {
      rethrow;
    } on PermanentSyncException {
      rethrow;
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<InventoryModel> pushDelete({
    required String operationId,
    required String id,
    required int expectedServerVersion,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final now =
          payload['deleted_at'] ?? DateTime.now().toUtc().toIso8601String();
      final deleteBody = {
        'is_deleted': true,
        'deleted_at': now,
        'updated_at': payload['updated_at'] ?? now,
        'server_version': expectedServerVersion + 1,
      };

      final updated = await supabaseClient
          .from(_tableName)
          .update(deleteBody)
          .eq('id', id)
          .eq('server_version', expectedServerVersion)
          .select()
          .maybeSingle();

      if (updated != null) {
        return InventoryModel.fromSupabase(Map<String, dynamic>.from(updated));
      }

      return await _handleVersionMismatchOrMissing(id);
    } on SyncConflictException {
      rethrow;
    } on PermanentSyncException {
      rethrow;
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<Never> _handleVersionMismatchOrMissing(String id) async {
    final current = await supabaseClient
        .from(_tableName)
        .select()
        .eq('id', id)
        .maybeSingle();

    if (current != null) {
      throw SyncConflictException(
        serverPayload: Map<String, dynamic>.from(current),
      );
    }

    throw const PermanentSyncException(
      statusCode: 404,
      message: 'Inventory item no longer exists on server',
    );
  }

  Exception _mapPostgrestException(PostgrestException e) {
    final code = e.code ?? '';
    const permanentCodes = {'23502', '23503', '23514', '22P02', '42501'};
    if (permanentCodes.contains(code)) {
      return PermanentSyncException(
        statusCode: code == '42501' ? 403 : 422,
        message: e.message,
      );
    }
    return ServerException(e.message);
  }
}
