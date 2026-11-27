import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../datasources/profile_local_datasource.dart';
import '../models/profile_models.dart';

final profileLocalDataSourceProvider = Provider<ProfileLocalDataSource>((ref) {
  return ProfileLocalDataSource(ref.watch(sessionStorageProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(profileLocalDataSourceProvider));
});

class ProfileRepository {
  const ProfileRepository(this._local);

  final ProfileLocalDataSource _local;

  Future<ProfileItem> fetchProfile() => _local.fetchProfile();

  Future<ProfileItem> updateProfile(UpdateProfileRequest request) {
    return _local.updateProfile(request);
  }

  Future<ProfileSettingsResult> updateSettings(ProfileSettingsRequest request) {
    return _local.updateSettings(request);
  }

  Future<void> changePassword(ChangePasswordRequest request) {
    return _local.changePassword(request);
  }
}
