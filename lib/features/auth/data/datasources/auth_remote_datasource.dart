import 'package:pacak/core/error/exceptions.dart';
import 'package:pacak/features/auth/data/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthRemoteDatasource {
  Future<UserModel> login(String email, String password);
  Future<void> logout();
  UserModel? getCurrentUser();
  bool hasActiveSession();
  String? getAccessToken();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDatasource {
  final SupabaseClient supabaseClient;

  AuthRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await supabaseClient.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw ServerException();
      }

      return UserModel.fromSupabaseUser(user);
    } on AuthException catch (e) {
      if (e.statusCode == '400' || e.code == 'invalid_credentials') {
        throw InvalidCredentialsException();
      }
      throw ServerException();
    } catch (_) {
      throw ServerException();
    }
  }

  @override
  Future<void> logout() async {
    try {
      await supabaseClient.auth.signOut();
    } catch (_) {
      throw ServerException();
    }
  }

  @override
  UserModel? getCurrentUser() {
    final user = supabaseClient.auth.currentUser;
    return user != null ? UserModel.fromSupabaseUser(user) : null;
  }

  @override
  bool hasActiveSession() {
    return supabaseClient.auth.currentSession != null;
  }

  @override
  String? getAccessToken() {
    return supabaseClient.auth.currentSession?.accessToken;
  }
}
