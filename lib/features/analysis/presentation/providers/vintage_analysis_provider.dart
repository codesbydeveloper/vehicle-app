import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/analysis_filter_query.dart';
import '../../data/models/vintage_analysis_models.dart';
import '../../data/repositories/vintage_analysis_repository.dart';

final vintageAnalysisDraftProvider = StateProvider<AnalysisFilterQuery>(
  (ref) => AnalysisFilterQuery.empty,
);

final vintageAnalysisAppliedQueryProvider =
    StateProvider<AnalysisFilterQuery?>((ref) => null);

final vintageAnalysisReportProvider = FutureProvider.autoDispose
    .family<VintageAnalysisReport, AnalysisFilterQuery>((ref, query) {
  return ref.watch(vintageAnalysisRepositoryProvider).fetchReport(query);
});
