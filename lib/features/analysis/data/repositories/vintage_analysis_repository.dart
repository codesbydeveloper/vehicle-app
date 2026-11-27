import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/analysis_local_datasource.dart';
import '../models/analysis_filter_query.dart';
import '../models/vintage_analysis_models.dart';
import 'mission_reliability_repository.dart';

final vintageAnalysisRepositoryProvider =
    Provider<VintageAnalysisRepository>((ref) {
  return VintageAnalysisRepository(
    local: ref.watch(analysisLocalDataSourceProvider),
  );
});

class VintageAnalysisRepository {
  const VintageAnalysisRepository({required this.local});

  final AnalysisLocalDataSource local;

  Future<VintageAnalysisReport> fetchReport(AnalysisFilterQuery query) {
    return local.fetchVintageAnalysis(query);
  }
}
