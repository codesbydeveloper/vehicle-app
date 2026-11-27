import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/small_arms_log_models.dart';
import '../../data/repositories/small_arms_log_repository.dart';

final smallArmsLogControllerProvider =
    AsyncNotifierProvider<SmallArmsLogController, SmallArmsLogItem?>(
      SmallArmsLogController.new,
    );

class SmallArmsLogController extends AsyncNotifier<SmallArmsLogItem?> {
  @override
  Future<SmallArmsLogItem?> build() async => null;

  Future<void> createSmallArmsLog(SmallArmsLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(smallArmsLogRepositoryProvider).createSmallArmsLog(request);
    });
  }

  Future<void> updateSmallArmsLog(int id, SmallArmsLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(smallArmsLogRepositoryProvider).updateSmallArmsLog(id, request);
    });
  }
}
