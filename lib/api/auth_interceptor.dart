// lib/api/auth_interceptor.dart
import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {
  @override
  //перехватываем запрос перед отправкой:
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['X-Api-Key'] = '42TFA7eDCPPBa6E9WH2QY0vIqeTgdZhZ88Xo1jJr';
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print('Ошибка API: ${err.response?.statusCode} - ${err.message}');
    super.onError(err, handler);
  }
}