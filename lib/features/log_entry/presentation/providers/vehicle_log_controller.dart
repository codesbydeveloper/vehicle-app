import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/vehicle_log_models.dart';
import '../../data/repositories/vehicle_log_repository.dart';

final vehicleLogControllerProvider =
    AsyncNotifierProvider<VehicleLogController, VehicleLogItem?>(
      VehicleLogController.new,
    );

class VehicleLogController extends AsyncNotifier<VehicleLogItem?> {
  @override
  Future<VehicleLogItem?> build() async => null;

  Future<void> createVehicleLog(VehicleLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(vehicleLogRepositoryProvider).createVehicleLog(request);
    });
  }

  Future<void> updateVehicleLog(int id, VehicleLogRequest request) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(vehicleLogRepositoryProvider).updateVehicleLog(id, request);
    });
  }
}
