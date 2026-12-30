abstract final class ApiConstants {
  static const origin = String.fromEnvironment(
    'API_ORIGIN',
    defaultValue: 'http://localhost:8080',
  );

  static const baseUrl = '$origin/api/v1';

  static const login = '/auth/login';
  static const refresh = '/auth/refresh';
  static const logout = '/auth/logout';
  static const me = '/auth/me';
  static const events = '/events';
  static const uploadImage = '/uploads/image';
}

String resolveImageUrl(String url, {String origin = ApiConstants.origin}) {
  final uri = Uri.parse(url);
  final isLocal = uri.host == 'localhost' || uri.host == '127.0.0.1';

  if (uri.hasScheme && !isLocal) return url;

  final path = uri.path.startsWith('/') ? uri.path : '/${uri.path}';
  return Uri.parse(origin).resolve(path).toString();
}
