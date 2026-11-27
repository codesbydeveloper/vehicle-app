import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/category_log_local_datasource.dart';
import '../models/small_arms_log_models.dart';
import 'vehicle_log_repository.dart';

final smallArmsLogRepositoryProvider = Provider<SmallArmsLogRepository>((ref) {
  return SmallArmsLogRepository(ref.watch(categoryLogLocalDataSourceProvider));
});

class SmallArmsLogRepository {
  const SmallArmsLogRepository(this._local);

  final CategoryLogLocalDataSource _local;

  Future<SmallArmsLogItem> createSmallArmsLog(SmallArmsLogRequest request) {
    return _local.createSmallArmsLog(request);
  }

  Future<SmallArmsLogsResult> fetchSmallArmsLogs({
    int page = 1,
    int limit = 10,
  }) {
    return _local.fetchSmallArmsLogs(page: page, limit: limit);
  }

  Future<SmallArmsLogItem> fetchSmallArmsLogById(int id) {
    return _local.fetchSmallArmsLogById(id);
  }

  Future<SmallArmsLogItem> updateSmallArmsLog(int id, SmallArmsLogRequest request) {
    return _local.updateSmallArmsLog(id, request);
  }

  Future<void> deleteSmallArmsLog(int id) {
    return _local.deleteSmallArmsLog(id);
  }
}
