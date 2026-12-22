import 'package:google_sign_in/google_sign_in.dart';
import 'package:pacak/core/error/exceptions.dart';
import 'package:pacak/features/auth/data/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthRemoteDatasource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> loginWithGoogle();
  Future<void> logout();
  UserModel? getCurrentUser();
  bool hasActiveSession();
  String? getAccessToken();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDatasource {
  final SupabaseClient supabaseClient;
  final GoogleSignIn googleSignIn;

  AuthRemoteDataSourceImpl({
    required this.supabaseClient,
    required this.googleSignIn,
  });

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await supabaseClient.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw const ServerException();
      }

      return UserModel.fromSupabaseUser(user);
    } on AuthException catch (e) {
      if (e.statusCode == '400' || e.code == 'invalid_credentials') {
        throw const InvalidCredentialsException();
      }
      throw ServerException(e.message);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UserModel> loginWithGoogle() async {
    try {
      final account = await googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const ServerException('No Google ID token found');
      }

      final authorization = await account.authorizationClient
          .authorizationForScopes(['email', 'profile']);

      final response = await supabaseClient.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: authorization?.accessToken,
      );

      final user = response.user;
      if (user == null) {
        throw const ServerException('Supabase user missing after Google login');
      }

      return UserModel.fromSupabaseUser(user);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthCancelledException();
      }
      throw ServerException(e.description ?? 'Google Sign-In failed');
    } on AuthException catch (e) {
      throw ServerException(e.message);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> logout() async {
    try {
      await supabaseClient.auth.signOut();
      try {
        await googleSignIn.signOut();
      } catch (_) {}
    } catch (e) {
      throw ServerException(e.toString());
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
