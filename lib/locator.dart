import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'api/auth_interceptor.dart';
import 'api/fact_service.dart';

final sl = GetIt.instance;

void setupLocator() {
  sl.registerLazySingleton<Dio>(() {
    final dio = Dio(BaseOptions(
      baseUrl: 'https://api.api-ninjas.com/v1/',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));
    
    dio.interceptors.addAll([
      AuthInterceptor(),
      PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true),
    ]);
    return dio;
  });

  // Регистрируем сервис
  sl.registerLazySingleton<FactService>(() => FactService(sl<Dio>()));
}