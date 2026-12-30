import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

class DioClient {
  DioClient({
    required TokenStorage storage,
    required void Function() onSessionExpired,
    HttpClientAdapter? adapter,
  }) {
    if (adapter != null) {
      dio.httpClientAdapter = adapter;
      publicDio.httpClientAdapter = adapter;
    }
    dio.interceptors.add(
      AuthInterceptor(
        storage: storage,
        publicDio: publicDio,
        onSessionExpired: onSessionExpired,
      ),
    );
  }

  /// untuk endpoint Bearer: `/auth/me`, `/events`, `/uploads/image`.
  final Dio dio = Dio(_options());

  /// untuk endpoint publik: login, refresh, logout.
  final Dio publicDio = Dio(_options());

  static BaseOptions _options() => BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      );
}