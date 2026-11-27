import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/analysis_local_datasource.dart';
import '../models/analysis_filter_query.dart';
import '../models/spare_analysis_models.dart';
import 'mission_reliability_repository.dart';

final spareAnalysisRepositoryProvider = Provider<SpareAnalysisRepository>((ref) {
  return SpareAnalysisRepository(
    local: ref.watch(analysisLocalDataSourceProvider),
  );
});

class SpareAnalysisRepository {
  const SpareAnalysisRepository({required this.local});

  final AnalysisLocalDataSource local;

  Future<SpareAnalysisReport> fetchReport(AnalysisFilterQuery query) {
    return local.fetchSpareAnalysis(query);
  }
}
