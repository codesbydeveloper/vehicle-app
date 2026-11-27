import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/auth_repository.dart';
import '../../../shared/providers/app_providers.dart';

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);

class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> login({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final response = await ref.read(authRepositoryProvider).login(
            identifier: identifier,
            password: password,
            rememberMe: rememberMe,
          );

      ref.read(currentUserProvider.notifier).state = response.user;
      ref.read(notificationsEnabledProvider.notifier).state =
          response.user.pushNotifications;
      ref.read(offlineSyncEnabledProvider.notifier).state =
          response.user.offlineSync;
    });
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    ref.read(currentUserProvider.notifier).state = null;
    state = const AsyncData(null);
  }

  Future<void> restoreSession() async {
    final user = await ref.read(authRepositoryProvider).loadSavedUser();
    if (user != null) {
      ref.read(currentUserProvider.notifier).state = user;
      ref.read(notificationsEnabledProvider.notifier).state = user.pushNotifications;
      ref.read(offlineSyncEnabledProvider.notifier).state = user.offlineSync;
    }
  }
}
