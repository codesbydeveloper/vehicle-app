import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../datasources/category_log_local_datasource.dart';
import '../models/vehicle_log_models.dart';

final categoryLogLocalDataSourceProvider = Provider<CategoryLogLocalDataSource>((ref) {
  return CategoryLogLocalDataSource(ref.watch(sessionStorageProvider));
});

final vehicleLogRepositoryProvider = Provider<VehicleLogRepository>((ref) {
  return VehicleLogRepository(ref.watch(categoryLogLocalDataSourceProvider));
});

class VehicleLogRepository {
  const VehicleLogRepository(this._local);

  final CategoryLogLocalDataSource _local;

  Future<VehicleLogItem> createVehicleLog(VehicleLogRequest request) {
    return _local.createVehicleLog(request);
  }

  Future<VehicleLogsResult> fetchVehicleLogs({
    int page = 1,
    int limit = 10,
  }) {
    return _local.fetchVehicleLogs(page: page, limit: limit);
  }

  Future<VehicleLogItem> fetchVehicleLogById(int id) {
    return _local.fetchVehicleLogById(id);
  }

  Future<VehicleLogItem> updateVehicleLog(int id, VehicleLogRequest request) {
    return _local.updateVehicleLog(id, request);
  }

  Future<void> deleteVehicleLog(int id) {
    return _local.deleteVehicleLog(id);
  }
}
