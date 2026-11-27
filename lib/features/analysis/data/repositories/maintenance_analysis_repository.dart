import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/analysis_local_datasource.dart';
import '../models/maintenance_analysis_models.dart';
import 'mission_reliability_repository.dart';

final maintenanceAnalysisRepositoryProvider =
    Provider<MaintenanceAnalysisRepository>((ref) {
  return MaintenanceAnalysisRepository(
    local: ref.watch(analysisLocalDataSourceProvider),
  );
});

class MaintenanceAnalysisRepository {
  const MaintenanceAnalysisRepository({required this.local});

  final AnalysisLocalDataSource local;

  Future<MaintenanceAnalysisReport> fetchReport(
    MaintenanceAnalysisQuery query,
  ) {
    return local.fetchMaintenanceAnalysis(query);
  }
}
