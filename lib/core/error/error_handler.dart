import 'package:dio/dio.dart';
import 'exceptions.dart';
import 'failures.dart';

class ErrorHandler {
  ErrorHandler._();

  static Failure handleException(Object exception) {
    if (exception is DioException) {
      return _handleDioError(exception);
    } else if (exception is ServerException) {
      return ServerFailure(message: exception.message, statusCode: exception.statusCode);
    } else if (exception is CacheException) {
      return CacheFailure(message: exception.message);
    } else if (exception is NetworkException) {
      return NetworkFailure(message: exception.message);
    } else if (exception is UnauthorizedException) {
      return UnauthorizedFailure(message: exception.message);
    }
    return ServerFailure(message: exception.toString().replaceAll('Exception: ', ''));
  }

  static Failure _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure(message: 'انتهت مهلة الاتصال بالخادم. يرجى المحاولة مرة أخرى.');

      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        final rawError = error.error?.toString() ?? error.message ?? '';
        if (rawError.contains('Connection reset') ||
            rawError.contains('Connection refused') ||
            rawError.contains('HandshakeException') ||
            rawError.contains('SocketException')) {
          return const ServerFailure(message: 'تعذر الاتصال بالخادم الرئيسي (Server Connection Reset). يرجى المحاولة لاحقاً.');
        }
        return const NetworkFailure(message: 'لا يوجد اتصال بالإنترنت. يرجى التحقق من اتصالك بالشبكة.');

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        String? serverMessage;

        if (data is Map) {
          if (data['errors'] is Map) {
            final errMap = data['errors'] as Map;
            final List<String> errMessages = [];
            errMap.forEach((key, val) {
              if (val is List) {
                errMessages.addAll(val.map((e) => e.toString()));
              } else if (val != null) {
                errMessages.add(val.toString());
              }
            });
            if (errMessages.isNotEmpty) {
              serverMessage = errMessages.join(', ');
            }
          } else if (data['message'] != null) {
            serverMessage = data['message'].toString();
          } else if (data['Message'] != null) {
            serverMessage = data['Message'].toString();
          } else if (data['title'] != null) {
            serverMessage = data['title'].toString();
          } else if (data['detail'] != null) {
            serverMessage = data['detail'].toString();
          }
        } else if (data is String && data.isNotEmpty && !data.contains('<!DOCTYPE html>')) {
          serverMessage = data;
        }

        switch (statusCode) {
          case 400:
            return ValidationFailure(
              message: (serverMessage != null && serverMessage.isNotEmpty)
                  ? serverMessage
                  : 'بيانات غير صحيحة. يرجى التأكد من البيانات المدخلة.',
            );
          case 401:
            return UnauthorizedFailure(
              message: (serverMessage != null && serverMessage.isNotEmpty && !serverMessage.toLowerCase().contains('unauthorized'))
                  ? serverMessage
                  : 'اسم المستخدم أو كلمة المرور غير صحيحة.',
            );
          case 403:
            return const ServerFailure(message: 'غير مصرح لك بالوصول لهذا الحساب أو الإجراء.', statusCode: 403);
          case 404:
            return const ServerFailure(message: 'المورد المطلوب غير موجود.', statusCode: 404);
          case 409:
            return ServerFailure(
              message: (serverMessage != null && serverMessage.isNotEmpty)
                  ? serverMessage
                  : 'توجد بيانات مكررة بالعمود أو السجل المطلوب.',
              statusCode: 409,
            );
          case 422:
            return ValidationFailure(
              message: (serverMessage != null && serverMessage.isNotEmpty)
                  ? serverMessage
                  : 'بيانات الطلب غير مكتملة.',
            );
          case 500:
          default:
            return ServerFailure(
              message: (serverMessage != null && serverMessage.isNotEmpty)
                  ? serverMessage
                  : 'حدث خطأ في الخادم ($statusCode). يرجى المحاولة لاحقاً.',
              statusCode: statusCode,
            );
        }

      case DioExceptionType.cancel:
        return const ServerFailure(message: 'تم إلغاء الطلب.');

      default:
        return const NetworkFailure(message: 'حدث خطأ في الاتصال، يرجى المحاولة لاحقاً.');
    }
  }
}
