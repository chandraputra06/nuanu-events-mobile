import 'package:dio/dio.dart';
import 'package:onboard_mobile/features/auth/data/models/auth_user.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';

class AuthRepository {
  const AuthRepository(this._client, this._storage);

  final DioClient _client;
  final TokenStorage _storage;

  Future<AuthUser> login(String email, String password) => guardApi(() async {
    final response = await _client.publicDio.post<Map<String, dynamic>>(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    await _storage.saveTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
    return AuthUser.fromJson(data['user'] as Map<String, dynamic>);
  });

  Future<AuthUser?> restoreSession() async {
    if (await _storage.readRefreshToken() == null) return null;
    try {
      return await guardApi(() async {
        final response = await _client.dio.get<Map<String, dynamic>>(
          ApiConstants.me,
        );
        return AuthUser.fromJson(
          response.data!['data'] as Map<String, dynamic>,
        );
      });
    } on ApiException catch (e) {
      if (e.statusCode == 401) return null;
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      final refreshToken = await _storage.readRefreshToken();
      if (refreshToken != null) {
        await _client.publicDio.post<dynamic>(
          ApiConstants.logout,
          data: {'refreshToken': refreshToken},
        );
      }
    } on DioException catch (_) {
      // Tetap lanjut hapus token lokal meski request logout gagal.
    } finally {
      await _storage.clear();
    }
  }
}