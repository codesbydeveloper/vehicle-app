import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/maintenance_analysis_models.dart';
import '../../data/repositories/maintenance_analysis_repository.dart';

final maintenanceGunsDraftProvider = StateProvider<MaintenanceAnalysisQuery>(
  (ref) => const MaintenanceAnalysisQuery(category: 'Gun'),
);

final maintenanceGunsAppliedQueryProvider =
    StateProvider<MaintenanceAnalysisQuery?>(
  (ref) => const MaintenanceAnalysisQuery(category: 'Gun'),
);

final maintenanceGunsReportProvider = FutureProvider.autoDispose
    .family<MaintenanceAnalysisReport, MaintenanceAnalysisQuery>((ref, query) {
  return ref.watch(maintenanceAnalysisRepositoryProvider).fetchReport(query);
});
