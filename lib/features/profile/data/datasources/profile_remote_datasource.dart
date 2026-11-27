import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/profile_models.dart';

class ProfileRemoteDataSource {
  const ProfileRemoteDataSource(this._dio);

  final Dio _dio;

  Future<ProfileItem> fetchProfile() async {
    final response = await _dio.safeGet(ApiEndpoints.profile);
    return _parseProfile(response.data, 'Invalid profile response.');
  }

  Future<ProfileItem> updateProfile(UpdateProfileRequest request) async {
    final response = await _dio.safePut(
      ApiEndpoints.profile,
      data: request.toJson(),
    );
    return _parseProfile(response.data, 'Invalid profile update response.');
  }

  Future<ProfileSettingsResult> updateSettings(ProfileSettingsRequest request) async {
    final response = await _dio.safePut(
      ApiEndpoints.profileSettings,
      data: request.toJson(),
    );
    final body = response.data;
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Invalid settings response.');
    }
    final data = body['data'] as Map<String, dynamic>? ?? body;
    return ProfileSettingsResult.fromJson(data);
  }

  Future<void> changePassword(ChangePasswordRequest request) async {
    final response = await _dio.safePut(
      ApiEndpoints.profileChangePassword,
      data: request.toJson(),
    );
    ensureApiSuccess(response.data);
  }

  ProfileItem _parseProfile(dynamic body, String message) {
    ensureApiSuccess(body);
    if (body is! Map<String, dynamic>) {
      throw FormatException(message);
    }
    final data = body['data'] as Map<String, dynamic>? ?? body;
    return ProfileItem.fromJson(data);
  }
}
