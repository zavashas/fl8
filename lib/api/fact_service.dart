import 'package:dio/dio.dart';
import '../models/fact.dart';

class FactService {
  final Dio _dio;
  FactService(this._dio);

  Future<List<Fact>> getRandomFacts() async { // Убрали параметр limit
    try {
      final response = await _dio.get('facts');

      if (response.statusCode == 200) {
        return (response.data as List)
            .map((e) => Fact.fromJson(e))
            .toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }
}