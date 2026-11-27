import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/analysis_filter_query.dart';
import '../../data/models/fault_analysis_models.dart';
import '../../data/repositories/fault_analysis_repository.dart';

final faultAnalysisDraftProvider = StateProvider<AnalysisFilterQuery>(
  (ref) => AnalysisFilterQuery.empty,
);

final faultAnalysisAppliedQueryProvider =
    StateProvider<AnalysisFilterQuery?>((ref) => null);

final faultAnalysisReportProvider = FutureProvider.autoDispose
    .family<FaultAnalysisReport, AnalysisFilterQuery>((ref, query) {
  return ref.watch(faultAnalysisRepositoryProvider).fetchReport(query);
});
