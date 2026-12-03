import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDioException(DioException e) {
    final response = e.response;
    final body = response?.data;
    if (body is Map && body['errors'] is List && (body['errors'] as List).isNotEmpty) {
      final first = (body['errors'] as List).first;
      if (first is Map && first['detail'] is String && (first['detail'] as String).isNotEmpty) {
        return ApiException(first['detail'] as String, statusCode: response?.statusCode);
      }
    }
    final code = response?.statusCode;
    if (code == 400) return const ApiException('Bad request. Check the request parameters.', statusCode: 400);
    if (code == 406) return const ApiException('Not acceptable. Check the Accept header.', statusCode: 406);
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException('Connection timed out. Please try again.');
      case DioExceptionType.sendTimeout:
        return const ApiException('Sending the request took too long.');
      case DioExceptionType.receiveTimeout:
        return const ApiException('The server took too long to respond.');
      case DioExceptionType.transformTimeout:
        return const ApiException('Processing the response took too long.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection.');
      case DioExceptionType.cancel:
        return const ApiException('Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const ApiException('Secure connection failed.');
      case DioExceptionType.badResponse:
        return ApiException('Request failed (${code ?? 'unknown'}).', statusCode: code);
      case DioExceptionType.unknown:
        return const ApiException('Something went wrong. Please try again.');
    }
  }

  @override
  String toString() => message;
}
