import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/category_log_local_datasource.dart';
import '../models/ee_mech_log_models.dart';
import 'vehicle_log_repository.dart';

final eeMechLogRepositoryProvider = Provider<EeMechLogRepository>((ref) {
  return EeMechLogRepository(ref.watch(categoryLogLocalDataSourceProvider));
});

class EeMechLogRepository {
  const EeMechLogRepository(this._local);

  final CategoryLogLocalDataSource _local;

  Future<EeMechLogItem> createEeMechLog(EeMechLogRequest request) {
    return _local.createEeMechLog(request);
  }

  Future<EeMechLogsResult> fetchEeMechLogs({
    int page = 1,
    int limit = 10,
  }) {
    return _local.fetchEeMechLogs(page: page, limit: limit);
  }

  Future<EeMechLogItem> fetchEeMechLogById(int id) {
    return _local.fetchEeMechLogById(id);
  }

  Future<EeMechLogItem> updateEeMechLog(int id, EeMechLogRequest request) {
    return _local.updateEeMechLog(id, request);
  }

  Future<void> deleteEeMechLog(int id) {
    return _local.deleteEeMechLog(id);
  }
}
