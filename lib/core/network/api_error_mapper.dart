import 'package:dio/dio.dart';

import 'api_exception.dart';

ApiException mapDioError(DioException error) {
  final response = error.response;
  final statusCode = response?.statusCode;
  final data = response?.data;

  final message = switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout =>
      'Connection timed out. Check your network.',
    DioExceptionType.connectionError => 'No internet connection.',
    DioExceptionType.badResponse =>
      _messageFromResponse(data) ?? 'Request failed ($statusCode).',
    DioExceptionType.cancel => 'Request cancelled.',
    _ => error.message ?? 'Something went wrong.',
  };

  return ApiException(message: message, statusCode: statusCode);
}

String? _messageFromResponse(dynamic data) {
  if (data is Map) {
    final message = data['message'] ?? data['error'] ?? data['detail'];
    if (message is String && message.isNotEmpty) return message;
  }
  if (data is String && data.isNotEmpty) return data;
  return null;
}
