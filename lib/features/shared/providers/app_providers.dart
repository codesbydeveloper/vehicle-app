import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/alert_item.dart';
import '../data/dummy_data.dart';
import '../models/equipment_category.dart';
import '../models/user_profile.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../../dashboard/data/repositories/dashboard_repository.dart';

final selectedCategoryProvider = StateProvider<String>((ref) => 'b_veh');

final equipmentCategoriesProvider = Provider<List<EquipmentCategory>>(
  (ref) => EquipmentCategories.all,
);

final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

final mainScaffoldKeyProvider = Provider<GlobalKey<ScaffoldState>>(
  (ref) => GlobalKey<ScaffoldState>(),
);

final drawerExpandedProvider = StateProvider<bool>((ref) => true);

final logEntryExpandedProvider = StateProvider<bool>((ref) => true);

final analysisExpandedProvider = StateProvider<bool>((ref) => true);

final localAlertsProvider = FutureProvider<List<AlertItem>>((ref) {
  return ref.watch(dashboardRepositoryProvider).getAlerts();
});

final alertsProvider = Provider<List<AlertItem>>((ref) {
  return ref.watch(localAlertsProvider).valueOrNull ?? const [];
});

final alertFilterProvider = StateProvider<String>((ref) => 'All');

final userProfileProvider = Provider<UserProfile>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user != null) return user.toProfile();
  return DummyData.userProfile;
});

final notificationsEnabledProvider = StateProvider<bool>((ref) => true);

final offlineSyncEnabledProvider = StateProvider<bool>((ref) => true);

final filteredAlertsProvider = Provider<List<AlertItem>>((ref) {
  final alerts = ref.watch(alertsProvider);
  final filter = ref.watch(alertFilterProvider);

  return switch (filter) {
    'Unread' => alerts.where((a) => !a.isRead).toList(),
    'Critical' =>
      alerts
          .where(
            (a) =>
                a.priority == AlertPriority.high ||
                a.type == AlertType.critical,
          )
          .toList(),
    'Maintenance' =>
      alerts.where((a) => a.type == AlertType.maintenance).toList(),
    _ => alerts,
  };
});
