import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/gun_log_models.dart';
import '../../data/repositories/gun_log_repository.dart';

final gunLogControllerProvider =
    AsyncNotifierProvider<GunLogController, GunLogItem?>(
      GunLogController.new,
    );

class GunLogController extends AsyncNotifier<GunLogItem?> {
  @override
  Future<GunLogItem?> build() async => null;

  Future<void> createGunLog(GunLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(gunLogRepositoryProvider).createGunLog(request);
    });
  }

  Future<void> updateGunLog(int id, GunLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(gunLogRepositoryProvider).updateGunLog(id, request);
    });
  }
}
