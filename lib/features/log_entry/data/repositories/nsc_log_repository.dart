import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/category_log_local_datasource.dart';
import '../models/nsc_log_models.dart';
import 'vehicle_log_repository.dart';

final nscLogRepositoryProvider = Provider<NscLogRepository>((ref) {
  return NscLogRepository(ref.watch(categoryLogLocalDataSourceProvider));
});

class NscLogRepository {
  const NscLogRepository(this._local);

  final CategoryLogLocalDataSource _local;

  Future<NscLogItem> createNscLog(NscLogRequest request) {
    return _local.createNscLog(request);
  }

  Future<NscLogsResult> fetchNscLogs({
    int page = 1,
    int limit = 10,
  }) {
    return _local.fetchNscLogs(page: page, limit: limit);
  }

  Future<NscLogItem> fetchNscLogById(int id) {
    return _local.fetchNscLogById(id);
  }

  Future<NscLogItem> updateNscLog(int id, NscLogRequest request) {
    return _local.updateNscLog(id, request);
  }

  Future<void> deleteNscLog(int id) {
    return _local.deleteNscLog(id);
  }
}
