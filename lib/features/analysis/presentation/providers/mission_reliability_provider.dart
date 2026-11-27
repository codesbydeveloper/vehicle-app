import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/analysis_filter_query.dart';
import '../../data/models/mission_reliability_models.dart';
import '../../data/repositories/mission_reliability_repository.dart';

final missionReliabilityDraftProvider = StateProvider<AnalysisFilterQuery>(
  (ref) => AnalysisFilterQuery.empty,
);

final missionReliabilityAppliedQueryProvider =
    StateProvider<AnalysisFilterQuery?>((ref) => null);

final missionReliabilityReportProvider = FutureProvider.autoDispose
    .family<MissionReliabilityReport, AnalysisFilterQuery>((ref, query) {
  return ref.watch(missionReliabilityRepositoryProvider).fetchReport(query);
});
