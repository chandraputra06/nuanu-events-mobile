import 'package:dio/dio.dart';

/// error message yang ready ditampilkan ke user.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  /// BE ngirim error message dengan `{ "error": KODE, "message": pesan }`.
  factory ApiException.fromDio(DioException e) {
    final body = e.response?.data;
    final json = body is Map<String, dynamic> ? body : const <String, dynamic>{};
    final status = e.response?.statusCode;

    return ApiException(
      json['message'] as String? ??
          (status == null
              ? 'Tidak bisa terhubung ke server. Periksa koneksi kamu.'
              : 'Request gagal ($status)'),
      statusCode: status,
      code: json['error'] as String?,
    );
  }

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}

/// run request dan mengubah [DioException] menjadi [ApiException].
Future<T> guardApi<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }
}