import 'dart:io';
import 'package:dio/dio.dart';

/// Automatically retries requests that fail due to transient server errors
/// such as "Connection reset by peer" (common on free-tier hosting like runasp.net)
class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;
  final Duration retryDelay;

  RetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
    this.retryDelay = const Duration(milliseconds: 600),
  });

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final extra = err.requestOptions.extra;
    final retryCount = (extra['retryCount'] as int?) ?? 0;

    final shouldRetry = retryCount < maxRetries && _isRetryable(err);

    if (shouldRetry) {
      await Future.delayed(retryDelay * (retryCount + 1));

      final options = err.requestOptions;
      options.extra['retryCount'] = retryCount + 1;

      try {
        final response = await dio.fetch(options);
        handler.resolve(response);
        return;
      } on DioException catch (e) {
        // Will be caught again by this interceptor if retries remain
        handler.next(e);
        return;
      }
    }

    handler.next(err);
  }

  bool _isRetryable(DioException err) {
    // Connection reset by peer / SSL handshake errors / timeout
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionTimeout) {
      return true;
    }

    final inner = err.error;
    if (inner is SocketException) {
      final msg = inner.message.toLowerCase();
      return msg.contains('connection reset') ||
          msg.contains('connection refused') ||
          msg.contains('broken pipe');
    }
    if (inner is HandshakeException) {
      return true;
    }

    return false;
  }
}
