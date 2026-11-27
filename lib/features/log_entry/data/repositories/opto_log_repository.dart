import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/category_log_local_datasource.dart';
import '../models/opto_log_models.dart';
import 'vehicle_log_repository.dart';

final optoLogRepositoryProvider = Provider<OptoLogRepository>((ref) {
  return OptoLogRepository(ref.watch(categoryLogLocalDataSourceProvider));
});

class OptoLogRepository {
  const OptoLogRepository(this._local);

  final CategoryLogLocalDataSource _local;

  Future<OptoLogItem> createOptoLog(OptoLogRequest request) {
    return _local.createOptoLog(request);
  }

  Future<OptoLogsResult> fetchOptoLogs({
    int page = 1,
    int limit = 10,
  }) {
    return _local.fetchOptoLogs(page: page, limit: limit);
  }

  Future<OptoLogItem> fetchOptoLogById(int id) {
    return _local.fetchOptoLogById(id);
  }

  Future<OptoLogItem> updateOptoLog(int id, OptoLogRequest request) {
    return _local.updateOptoLog(id, request);
  }

  Future<void> deleteOptoLog(int id) {
    return _local.deleteOptoLog(id);
  }
}
