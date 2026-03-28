import 'package:client/core/network/dio_provider.dart';
import 'package:client/features/auth/domain/user_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  Future<UserModel?> getMe() async {
    try {
      debugPrint('AuthRepository: Fetching /auth/me...');
      final response = await _dio.get('/auth/me');
      debugPrint('AuthRepository: /auth/me Success - ${response.data}');
      return UserModel.fromJson(response.data);
    } catch (e) {
      debugPrint('AuthRepository: /auth/me Error - $e');
      return null;
    }
  }

  Future<String> login(String email, String password) async {
    try {
      debugPrint('AuthRepository: Logging in with $email...');
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      debugPrint(
          'AuthRepository: Login Success, Token: ${response.data['accessToken']}');
      return response.data['accessToken'];
    } catch (e) {
      debugPrint('AuthRepository: Login Error - $e');
      rethrow;
    }
  }

  Future<String> register({
    required String email,
    required String password,
    required String nickname,
    String? profileImage,
    required String provider,
    String? providerId,
  }) async {
    final response = await _dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      'nickname': nickname,
      'profileImage': profileImage,
      'provider': provider,
      'providerId': providerId,
    });
    return response.data['accessToken'];
  }

  Future<bool> checkEmailDuplicate(String email) async {
    try {
      final response = await _dio.post('/auth/check-duplicate', data: {
        'email': email,
      });
      if (response.data == null) return false;
      return response.data['isEmailDuplicate'] ?? false;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {}

  Future<void> claimReward() async {
    await _dio.post('/auth/reward-extra');
  }

  Future<String> socialLogin({
    required String email,
    required String nickname,
    String? profileImage,
    required String provider,
    required String providerId,
  }) async {
    final response = await _dio.post('/auth/social-login', data: {
      'email': email,
      'nickname': nickname,
      'profileImage': profileImage,
      'provider': provider,
      'providerId': providerId,
    });
    return response.data['accessToken'];
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(dioProvider));
});
