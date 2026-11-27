import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/alerts/presentation/pages/alerts_page.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/presentation/providers/user_permissions_provider.dart';
import '../../features/analysis/presentation/pages/analysis_page.dart';
import '../../features/analysis/presentation/pages/fault_analysis_page.dart';
import '../../features/analysis/presentation/pages/maintenance_guns_analysis_page.dart';
import '../../features/analysis/presentation/pages/maintenance_vehicles_analysis_page.dart';
import '../../features/analysis/presentation/pages/spare_analysis_page.dart';
import '../../features/analysis/presentation/pages/vintage_analysis_page.dart';
import '../../features/analysis/presentation/pages/mission_reliability_analysis_page.dart';
import '../../features/analysis/presentation/pages/log_detail_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/log_entry/presentation/models/log_category.dart';
import '../../features/log_entry/presentation/pages/category_log_pages.dart';
import '../../features/log_entry/presentation/pages/log_form_factory.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../widgets/common/main_shell.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const analysis = '/analysis';
  static const analysisMissionReliability = '/analysis/mission-reliability';
  static const analysisFault = '/analysis/fault';
  static const analysisSpare = '/analysis/spare';
  static const analysisMaintenanceGuns = '/analysis/maintenance-guns';
  static const analysisMaintenanceVehicles = '/analysis/maintenance-vehicles';
  static const analysisVintage = '/analysis/vintage';
  static const alerts = '/alerts';
  static const profile = '/profile';
  static const vehicleLog = '/log/vehicle';
  static const eeMechLog = '/log/ee-mech';
  static const tcmLog = '/log/tcm';
  static const optoLog = '/log/opto';
  static const nscLog = '/log/nsc';
  static const smallArmsLog = '/log/small-arms';
  static const gunLog = '/log/gun';

  static String logDetail(int id) => '/logs/$id';

  static String logAddRoute(LogCategory category) => '${category.listRoute}/add';
  static String logDetailRoute(LogCategory category, int id) => category.detailRoute(id);
  static String logEditRoute(LogCategory category, int id) => category.editRoute(id);
}

GoRoute _logCategoryRoute(LogCategory category) {
  return GoRoute(
    path: category.listRoute,
    builder: (context, state) => CategoryLogListPage(category: category),
    routes: [
      GoRoute(
        path: 'add',
        builder: (context, state) => buildLogFormPage(
          category,
          initialRegdNo: state.uri.queryParameters['regdNo'],
        ),
      ),
      GoRoute(
        path: ':id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return CategoryLogDetailPage(category: category, logId: id);
        },
        routes: [
          GoRoute(
            path: 'edit',
            builder: (context, state) {
              final id = int.parse(state.pathParameters['id']!);
              return buildLogFormPage(category, logId: id);
            },
          ),
        ],
      ),
    ],
  );
}

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(this._ref) {
    _ref.listen(currentUserProvider, (previous, next) => notifyListeners());
  }

  final Ref _ref;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final user = ref.read(currentUserProvider);

      if (location == AppRoutes.splash) {
        return null;
      }

      if (user == null && location != AppRoutes.login) {
        return AppRoutes.login;
      }

      if (user != null && location == AppRoutes.login) {
        return AppRoutes.dashboard;
      }

      if (user != null &&
          !user.canManageData &&
          isLogWriteRoute(location)) {
        return logListRouteForWriteRoute(location) ?? AppRoutes.dashboard;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: AppRoutes.analysis,
            builder: (context, state) => const AnalysisPage(),
            routes: [
              GoRoute(
                path: 'mission-reliability',
                builder: (context, state) => const MissionReliabilityAnalysisPage(),
              ),
              GoRoute(
                path: 'fault',
                builder: (context, state) => const FaultAnalysisPage(),
              ),
              GoRoute(
                path: 'spare',
                builder: (context, state) => const SpareAnalysisPage(),
              ),
              GoRoute(
                path: 'maintenance-guns',
                builder: (context, state) => const MaintenanceGunsAnalysisPage(),
              ),
              GoRoute(
                path: 'maintenance-vehicles',
                builder: (context, state) => const MaintenanceVehiclesAnalysisPage(),
              ),
              GoRoute(
                path: 'vintage',
                builder: (context, state) => const VintageAnalysisPage(),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.alerts,
            builder: (context, state) => const AlertsPage(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),
      for (final category in LogCategory.values) _logCategoryRoute(category),
      GoRoute(
        path: '/logs/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return LogDetailPage(logId: id);
        },
      ),
    ],
  );
});
