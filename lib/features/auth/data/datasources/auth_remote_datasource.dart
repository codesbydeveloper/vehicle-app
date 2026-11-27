import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/auth_models.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<LoginResponse> login(LoginRequest request) async {
    final response = await _dio.safePost(ApiEndpoints.login, data: request.toJson());
    final body = response.data;

    ensureApiSuccess(body);

    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid login response.');
    }

    return LoginResponse.fromJson(body);
  }

  Future<void> logout() async {
    final response = await _dio.safePost(ApiEndpoints.logout);
    ensureApiSuccess(response.data);
  }
}
