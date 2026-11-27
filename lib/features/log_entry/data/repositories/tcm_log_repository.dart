import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/category_log_local_datasource.dart';
import '../models/tcm_log_models.dart';
import 'vehicle_log_repository.dart';

final tcmLogRepositoryProvider = Provider<TcmLogRepository>((ref) {
  return TcmLogRepository(ref.watch(categoryLogLocalDataSourceProvider));
});

class TcmLogRepository {
  const TcmLogRepository(this._local);

  final CategoryLogLocalDataSource _local;

  Future<TcmLogItem> createTcmLog(TcmLogRequest request) {
    return _local.createTcmLog(request);
  }

  Future<TcmLogsResult> fetchTcmLogs({
    int page = 1,
    int limit = 10,
  }) {
    return _local.fetchTcmLogs(page: page, limit: limit);
  }

  Future<TcmLogItem> fetchTcmLogById(int id) {
    return _local.fetchTcmLogById(id);
  }

  Future<TcmLogItem> updateTcmLog(int id, TcmLogRequest request) {
    return _local.updateTcmLog(id, request);
  }

  Future<void> deleteTcmLog(int id) {
    return _local.deleteTcmLog(id);
  }
}
