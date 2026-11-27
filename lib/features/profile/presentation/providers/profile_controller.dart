import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/data/repositories/auth_repository.dart';
import '../../data/models/profile_models.dart';
import '../../data/repositories/profile_repository.dart';

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, ProfileItem>(
      ProfileController.new,
    );

class ProfileController extends AsyncNotifier<ProfileItem> {
  @override
  Future<ProfileItem> build() async {
    return ref.read(profileRepositoryProvider).fetchProfile();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(profileRepositoryProvider).fetchProfile();
    });
  }

  Future<void> updateProfile(UpdateProfileRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final profile = await ref.read(profileRepositoryProvider).updateProfile(request);
      await _syncSessionUser();
      return profile;
    });
  }

  Future<void> _syncSessionUser() async {
    final user = await ref.read(authRepositoryProvider).loadSavedUser();
    if (user != null) {
      ref.read(currentUserProvider.notifier).state = user;
    }
  }

  Future<void> updateSettings({
    required bool pushNotifications,
    required bool offlineSync,
  }) async {
    final previous = state.valueOrNull;
    if (previous == null) return;

    state = AsyncData(
      previous.copyWith(
        pushNotifications: pushNotifications,
        offlineSync: offlineSync,
      ),
    );

    try {
      final result = await ref.read(profileRepositoryProvider).updateSettings(
            ProfileSettingsRequest(
              pushNotifications: pushNotifications,
              offlineSync: offlineSync,
            ),
          );
      state = AsyncData(
        previous.copyWith(
          pushNotifications: result.pushNotifications,
          offlineSync: result.offlineSync,
        ),
      );
      await _syncSessionUser();
    } catch (error) {
      state = AsyncData(previous);
      rethrow;
    }
  }

  Future<void> changePassword(ChangePasswordRequest request) async {
    await ref.read(profileRepositoryProvider).changePassword(request);
  }
}
