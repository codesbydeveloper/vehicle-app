import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/tcm_log_models.dart';
import '../../data/repositories/tcm_log_repository.dart';

final tcmLogControllerProvider =
    AsyncNotifierProvider<TcmLogController, TcmLogItem?>(
      TcmLogController.new,
    );

class TcmLogController extends AsyncNotifier<TcmLogItem?> {
  @override
  Future<TcmLogItem?> build() async => null;

  Future<void> createTcmLog(TcmLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(tcmLogRepositoryProvider).createTcmLog(request);
    });
  }

  Future<void> updateTcmLog(int id, TcmLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(tcmLogRepositoryProvider).updateTcmLog(id, request);
    });
  }
}
