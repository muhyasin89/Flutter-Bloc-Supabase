import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

abstract class AuthLocalDatasources {
  Future<void> cacheToken(String token);
  Future<String?> getCachedToken();
  Future<void> clearToken();
  Future<void> cachedUser(UserModel user);
  Future<UserModel?> getCacheUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDatasources {
  final SharedPreferences sharedPreferences;
  static const String _cachedTokenKey = 'CACHED_TOKEN';
  static const String _cachedUserKey = 'CACHED_USER';

  AuthLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheToken(String token) async {
    await sharedPreferences.setString(_cachedTokenKey, token);
  }

  @override
  Future<void> clearToken() async {
    await sharedPreferences.remove(_cachedTokenKey);
    await sharedPreferences.remove(_cachedUserKey);
  }

  @override
  Future<void> cachedUser(UserModel user) async {
    await sharedPreferences.setString(_cachedUserKey, json.encode(user.toJson()));
  }

  @override
  Future<String?> getCachedToken() async {
    return sharedPreferences.getString(_cachedTokenKey);
  }

  @override
  Future<UserModel?> getCacheUser() async {
    final jsonString = sharedPreferences.getString(_cachedUserKey);

    if (jsonString != null) {
      return UserModel.fromJson(json.decode(jsonString) as Map<String, dynamic>);
    }

    return null;
  }
}
