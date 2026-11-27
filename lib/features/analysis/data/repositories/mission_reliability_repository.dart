import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/analysis_local_datasource.dart';
import '../models/analysis_filter_query.dart';
import '../models/mission_reliability_models.dart';

final analysisLocalDataSourceProvider = Provider<AnalysisLocalDataSource>((ref) {
  return const AnalysisLocalDataSource();
});

final missionReliabilityRepositoryProvider =
    Provider<MissionReliabilityRepository>((ref) {
  return MissionReliabilityRepository(
    local: ref.watch(analysisLocalDataSourceProvider),
  );
});

class MissionReliabilityRepository {
  const MissionReliabilityRepository({required this.local});

  final AnalysisLocalDataSource local;

  Future<MissionReliabilityReport> fetchReport(AnalysisFilterQuery query) {
    return local.fetchMissionReliability(query);
  }
}
