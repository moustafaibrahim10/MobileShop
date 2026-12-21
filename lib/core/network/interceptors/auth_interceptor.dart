import 'package:dio/dio.dart';
import '../../services/local_storage_service.dart';
import '../api_constants.dart';

typedef OnUnauthorizedCallback = void Function();

class AuthInterceptor extends Interceptor {
  final LocalStorageService localStorageService;
  final OnUnauthorizedCallback? onUnauthorized;

  static const String keyToken = 'access_token';

  AuthInterceptor({
    required this.localStorageService,
    this.onUnauthorized,
  });

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!options.path.contains(ApiConstants.login)) {
      final token = localStorageService.getString(keyToken);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      localStorageService.remove(keyToken);
      localStorageService.remove('user_session_data');
      if (onUnauthorized != null) {
        onUnauthorized!();
      }
    }
    handler.next(err);
  }
}
