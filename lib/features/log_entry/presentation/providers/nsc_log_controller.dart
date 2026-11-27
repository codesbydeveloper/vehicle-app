import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/nsc_log_models.dart';
import '../../data/repositories/nsc_log_repository.dart';

final nscLogControllerProvider =
    AsyncNotifierProvider<NscLogController, NscLogItem?>(
      NscLogController.new,
    );

class NscLogController extends AsyncNotifier<NscLogItem?> {
  @override
  Future<NscLogItem?> build() async => null;

  Future<void> createNscLog(NscLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(nscLogRepositoryProvider).createNscLog(request);
    });
  }

  Future<void> updateNscLog(int id, NscLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(nscLogRepositoryProvider).updateNscLog(id, request);
    });
  }
}
