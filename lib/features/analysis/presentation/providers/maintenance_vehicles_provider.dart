import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/maintenance_analysis_models.dart';
import '../../data/repositories/maintenance_analysis_repository.dart';

final maintenanceVehiclesDraftProvider = StateProvider<MaintenanceAnalysisQuery>(
  (ref) => const MaintenanceAnalysisQuery(category: 'Vehicle'),
);

final maintenanceVehiclesAppliedQueryProvider =
    StateProvider<MaintenanceAnalysisQuery?>(
  (ref) => const MaintenanceAnalysisQuery(category: 'Vehicle'),
);

final maintenanceVehiclesReportProvider = FutureProvider.autoDispose
    .family<MaintenanceAnalysisReport, MaintenanceAnalysisQuery>((ref, query) {
  return ref.watch(maintenanceAnalysisRepositoryProvider).fetchReport(query);
});
