import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/analysis_log.dart';
import '../datasources/logs_local_datasource.dart';
import '../models/log_models.dart';

final logsLocalDataSourceProvider = Provider<LogsLocalDataSource>((ref) {
  return const LogsLocalDataSource();
});

final logsRepositoryProvider = Provider<LogsRepository>((ref) {
  return LogsRepository(ref.watch(logsLocalDataSourceProvider));
});

class LogsRepository {
  const LogsRepository(this._local);

  final LogsLocalDataSource _local;

  Future<LogsResult> fetchLogs(LogsQuery query) => _local.fetchLogs(query);

  Future<AnalysisSummary> fetchSummary(LogsQuery query) => _local.fetchSummary(query);

  Future<LogItem> fetchLogById(int id) => _local.fetchLogById(id);
}
