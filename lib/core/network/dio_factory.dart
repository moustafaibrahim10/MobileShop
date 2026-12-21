import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import '../services/local_storage_service.dart';
import 'api_constants.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/retry_interceptor.dart';

class DioFactory {
  DioFactory._();

  static Dio getDio({
    required LocalStorageService localStorageService,
    OnUnauthorizedCallback? onUnauthorized,
  }) {
    final dio = Dio();

    dio.options = BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(milliseconds: ApiConstants.connectionTimeout),
      receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
      followRedirects: true,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
      },
    );

    if (!kIsWeb) {
      dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.badCertificateCallback =
              (X509Certificate cert, String host, int port) => true;
          // Disable persistent connections to prevent 'Connection reset by peer'
          // on free-tier servers that aggressively close idle connections
          client.maxConnectionsPerHost = 3;
          return client;
        },
      );
    }

    dio.interceptors.addAll([
      RetryInterceptor(dio: dio),
      AuthInterceptor(
        localStorageService: localStorageService,
        onUnauthorized: onUnauthorized,
      ),
      LoggingInterceptor(),
    ]);

    return dio;
  }
}
