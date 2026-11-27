import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/analysis_log.dart';
import '../../data/models/log_models.dart';
import '../../data/repositories/logs_repository.dart';

/// Draft filter values edited in the Analysis form.
final analysisDraftProvider = StateProvider<LogsQuery>((ref) => const LogsQuery());

/// Applied query used for API requests.
final analysisQueryProvider = StateProvider<LogsQuery>((ref) => const LogsQuery());

final analysisLogsProvider = FutureProvider<LogsResult>((ref) {
  final query = ref.watch(analysisQueryProvider);
  return ref.watch(logsRepositoryProvider).fetchLogs(query);
});

final analysisLogSummaryProvider = FutureProvider<AnalysisSummary>((ref) {
  final query = ref.watch(analysisQueryProvider);
  return ref.watch(logsRepositoryProvider).fetchSummary(query);
});

final logDetailProvider = FutureProvider.family<LogItem, int>((ref, id) {
  return ref.watch(logsRepositoryProvider).fetchLogById(id);
});
