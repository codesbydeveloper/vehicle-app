import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/alert_item.dart';
import '../../../shared/models/dashboard_summary.dart';
import '../datasources/dashboard_local_datasource.dart';

final dashboardLocalDataSourceProvider = Provider<DashboardLocalDataSource>((ref) {
  return const DashboardLocalDataSource();
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(dashboardLocalDataSourceProvider));
});

final dashboardSummaryProvider = FutureProvider<DashboardSummary>((ref) {
  return ref.watch(dashboardRepositoryProvider).getSummary();
});

class DashboardRepository {
  const DashboardRepository(this._local);

  final DashboardLocalDataSource _local;

  Future<DashboardSummary> getSummary() => _local.fetchDashboard();

  Future<List<AlertItem>> getAlerts() => _local.fetchAlerts();
}
