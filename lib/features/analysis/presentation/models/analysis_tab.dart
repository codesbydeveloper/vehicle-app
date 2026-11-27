import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/router/app_router.dart';

class AnalysisTab {
  const AnalysisTab({
    required this.label,
    required this.route,
    required this.icon,
  });

  final String label;
  final String route;
  final IconData icon;

  static const missionReliability = AnalysisTab(
    label: 'Mission Reliability Analysis',
    route: AppRoutes.analysisMissionReliability,
    icon: LucideIcons.shieldCheck,
  );

  static const fault = AnalysisTab(
    label: 'Fault Analysis',
    route: AppRoutes.analysisFault,
    icon: LucideIcons.triangleAlert,
  );

  static const spare = AnalysisTab(
    label: 'Spare Analysis',
    route: AppRoutes.analysisSpare,
    icon: LucideIcons.package,
  );

  static const maintenanceGuns = AnalysisTab(
    label: 'Maintenance Analysis - Guns',
    route: AppRoutes.analysisMaintenanceGuns,
    icon: LucideIcons.bomb,
  );

  static const maintenanceVehicles = AnalysisTab(
    label: 'Maintenance Analysis - Vehicles',
    route: AppRoutes.analysisMaintenanceVehicles,
    icon: LucideIcons.car,
  );

  static const vintage = AnalysisTab(
    label: 'Vintage Analysis',
    route: AppRoutes.analysisVintage,
    icon: LucideIcons.history,
  );

  static const all = [
    missionReliability,
    fault,
    spare,
    maintenanceGuns,
    maintenanceVehicles,
    vintage,
  ];

  static bool matchesRoute(String route) {
    return route == AppRoutes.analysis || route.startsWith('${AppRoutes.analysis}/');
  }
}
