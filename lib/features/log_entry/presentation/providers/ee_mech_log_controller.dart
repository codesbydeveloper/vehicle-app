import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/ee_mech_log_models.dart';
import '../../data/repositories/ee_mech_log_repository.dart';

final eeMechLogControllerProvider =
    AsyncNotifierProvider<EeMechLogController, EeMechLogItem?>(
      EeMechLogController.new,
    );

class EeMechLogController extends AsyncNotifier<EeMechLogItem?> {
  @override
  Future<EeMechLogItem?> build() async => null;

  Future<void> createEeMechLog(EeMechLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(eeMechLogRepositoryProvider).createEeMechLog(request);
    });
  }

  Future<void> updateEeMechLog(int id, EeMechLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(eeMechLogRepositoryProvider).updateEeMechLog(id, request);
    });
  }
}
