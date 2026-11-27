import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/analysis_local_datasource.dart';
import '../models/analysis_filter_query.dart';
import '../models/fault_analysis_models.dart';
import 'mission_reliability_repository.dart';

final faultAnalysisRepositoryProvider = Provider<FaultAnalysisRepository>((ref) {
  return FaultAnalysisRepository(
    local: ref.watch(analysisLocalDataSourceProvider),
  );
});

class FaultAnalysisRepository {
  const FaultAnalysisRepository({required this.local});

  final AnalysisLocalDataSource local;

  Future<FaultAnalysisReport> fetchReport(AnalysisFilterQuery query) {
    return local.fetchFaultAnalysis(query);
  }
}
