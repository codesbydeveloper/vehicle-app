import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/analysis_filter_query.dart';
import '../../data/models/spare_analysis_models.dart';
import '../../data/repositories/spare_analysis_repository.dart';

final spareAnalysisDraftProvider = StateProvider<AnalysisFilterQuery>(
  (ref) => AnalysisFilterQuery.empty,
);

final spareAnalysisAppliedQueryProvider =
    StateProvider<AnalysisFilterQuery?>((ref) => null);

final spareAnalysisReportProvider = FutureProvider.autoDispose
    .family<SpareAnalysisReport, AnalysisFilterQuery>((ref, query) {
  return ref.watch(spareAnalysisRepositoryProvider).fetchReport(query);
});
