import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';

/// [QueuedInterceptor] untuk menyisipkan token dan refresh 1x saat 401.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this._storage,
    required this._publicDio,
    required this._onSessionExpired,
  });

  final TokenStorage _storage;

  /// Dio tanpa interceptor ini untuk refresh & retry 1x agar bebas deadlock.
  final Dio _publicDio;

  final void Function() _onSessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await _storage.readAccessToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    } catch (e, s) {
      handler.reject(
        DioException(requestOptions: options, error: e, stackTrace: s),
      );
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) return handler.next(err);

    try {
      final token = await _freshToken(err.requestOptions);
      if (token == null) return handler.next(err);
      handler.resolve(await _retry(err.requestOptions, token));
    } on DioException catch (e) {
      handler.next(e);
    } catch (_) {
      handler.next(err);
    }
  }

  /// Token baru untuk retry, atau null jika sesi habis.
  Future<String?> _freshToken(RequestOptions failed) async {
    final current = await _storage.readAccessToken();
    final sent = failed.headers['Authorization'];
    if (current != null && sent != 'Bearer $current') return current;

    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null) {
      // Hindari notifikasi ganda jika sudah logout.
      if (current != null) await _expireSession();
      return null;
    }

    try {
      final response = await _publicDio.post<Map<String, dynamic>>(
        ApiConstants.refresh,
        data: {'refreshToken': refreshToken},
      );
      final data = response.data!['data'] as Map<String, dynamic>;
      final accessToken = data['accessToken'] as String;

      // case user logout selagi refresh token berjalan.
      if (await _storage.readRefreshToken() != refreshToken) return null;

      await _storage.saveAccessToken(accessToken);
      return accessToken;
    } on DioException catch (e) {
      // cuma expire kalau token ditolak server (bukan error jaringan).
      final rejected = const {400, 401, 403}.contains(e.response?.statusCode);
      if (!rejected) rethrow;
      await _expireSession();
      return null;
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions failed, String token) {
    final data = failed.data;
    return _publicDio.fetch<dynamic>(
      failed.copyWith(
        headers: {...failed.headers, 'Authorization': 'Bearer $token'},
        // Clone FormData karena hanya bisa dikirim sekali.
        data: data is FormData ? data.clone() : data,
      ),
    );
  }

  Future<void> _expireSession() async {
    await _storage.clear();
    _onSessionExpired();
  }
}