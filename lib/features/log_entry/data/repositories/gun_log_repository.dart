import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/category_log_local_datasource.dart';
import '../models/gun_log_models.dart';
import 'vehicle_log_repository.dart';

final gunLogRepositoryProvider = Provider<GunLogRepository>((ref) {
  return GunLogRepository(ref.watch(categoryLogLocalDataSourceProvider));
});

class GunLogRepository {
  const GunLogRepository(this._local);

  final CategoryLogLocalDataSource _local;

  Future<GunLogItem> createGunLog(GunLogRequest request) {
    return _local.createGunLog(request);
  }

  Future<GunLogsResult> fetchGunLogs({
    int page = 1,
    int limit = 10,
  }) {
    return _local.fetchGunLogs(page: page, limit: limit);
  }

  Future<GunLogItem> fetchGunLogById(int id) {
    return _local.fetchGunLogById(id);
  }

  Future<GunLogItem> updateGunLog(int id, GunLogRequest request) {
    return _local.updateGunLog(id, request);
  }

  Future<void> deleteGunLog(int id) {
    return _local.deleteGunLog(id);
  }
}
