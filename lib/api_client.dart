import 'package:dio/dio.dart';

class ApiClient {
  ApiClient._()
      : dio = Dio(BaseOptions(
          baseUrl: 'https://kitsu.app/api/edge',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 10),
          headers: const {
            'Accept': 'application/vnd.api+json',
            'Content-Type': 'application/vnd.api+json',
          },
        ));

  static final ApiClient instance = ApiClient._();
  final Dio dio;
}
