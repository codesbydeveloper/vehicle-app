import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/opto_log_models.dart';
import '../../data/repositories/opto_log_repository.dart';

final optoLogControllerProvider =
    AsyncNotifierProvider<OptoLogController, OptoLogItem?>(
      OptoLogController.new,
    );

class OptoLogController extends AsyncNotifier<OptoLogItem?> {
  @override
  Future<OptoLogItem?> build() async => null;

  Future<void> createOptoLog(OptoLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(optoLogRepositoryProvider).createOptoLog(request);
    });
  }

  Future<void> updateOptoLog(int id, OptoLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(optoLogRepositoryProvider).updateOptoLog(id, request);
    });
  }
}
