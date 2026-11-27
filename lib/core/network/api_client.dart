import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/data/models/auth_models.dart';
import 'api_config.dart';
import 'api_error_mapper.dart';
import 'api_exception.dart';

const _tokenKey = 'auth_token';
const _userKey = 'auth_user';

final sessionStorageProvider = Provider<SessionStorage>((ref) {
  return SessionStorage();
});

final dioProvider = Provider<Dio>((ref) {
  final sessionStorage = ref.watch(sessionStorageProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await sessionStorage.readToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ),
  );

  return dio;
});

class SessionStorage {
  SessionStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> saveToken(String token) => _storage.write(key: _tokenKey, value: token);

  Future<AuthUser?> readUser() async {
    final raw = await _storage.read(key: _userKey);
    if (raw == null || raw.isEmpty) return null;
    return AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveUser(AuthUser user) =>
      _storage.write(key: _userKey, value: jsonEncode(user.toJson()));

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}

extension DioX on Dio {
  Future<Response<dynamic>> safeGet(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await get(path, queryParameters: queryParameters);
    } on DioException catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Response<dynamic>> safePost(
    String path, {
    dynamic data,
  }) async {
    try {
      return await post(path, data: data);
    } on DioException catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Response<dynamic>> safePut(
    String path, {
    dynamic data,
  }) async {
    try {
      return await put(path, data: data);
    } on DioException catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Response<dynamic>> safeDelete(
    String path, {
    dynamic data,
  }) async {
    try {
      return await delete(path, data: data);
    } on DioException catch (error) {
      throw mapDioError(error);
    }
  }

  Future<Response<List<int>>> safeDownload(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await get<List<int>>(
        path,
        queryParameters: queryParameters,
        options: Options(responseType: ResponseType.bytes),
      );
    } on DioException catch (error) {
      throw mapDioError(error);
    }
  }
}

void ensureApiSuccess(dynamic body) {
  if (body is Map && body['success'] == false) {
    throw ApiException(
      message: body['message'] as String? ?? 'Request failed.',
    );
  }
}
