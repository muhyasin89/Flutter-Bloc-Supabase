import 'package:pacak/core/error/exceptions.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseCrudDataSource<T> {
  final SupabaseClient supabaseClient;
  final String tableName;
  final T Function(Map<String, dynamic> row) fromJson;

  const SupabaseCrudDataSource({
    required this.supabaseClient,
    required this.tableName,
    required this.fromJson,
  });

  String requireUserId() {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null || userId.isEmpty) {
      throw const ServerException('User not authenticated');
    }
    return userId;
  }

  Future<List<T>> getAll() async {
    try {
      final rows = await supabaseClient
          .from(tableName)
          .select()
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false);

      return rows
          .map((row) => fromJson(Map<String, dynamic>.from(row)))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException(e.message);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<T> getById(String id) async {
    try {
      final row = await supabaseClient
          .from(tableName)
          .select()
          .eq('id', id)
          .isFilter('deleted_at', null)
          .single();

      return fromJson(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      throw ServerException(e.message);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<T> create(Map<String, dynamic> payload) async {
    try {
      final row = await supabaseClient
          .from(tableName)
          .insert(payload)
          .select()
          .single();

      return fromJson(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      throw ServerException(e.message);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<T> update(String id, Map<String, dynamic> payload) async {
    try {
      final row = await supabaseClient
          .from(tableName)
          .update(payload)
          .eq('id', id)
          .select()
          .single();

      return fromJson(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      throw ServerException(e.message);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> delete(String id) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      await supabaseClient
          .from(tableName)
          .update({'deleted_at': now, 'updated_at': now})
          .eq('id', id);
    } on PostgrestException catch (e) {
      throw ServerException(e.message);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
