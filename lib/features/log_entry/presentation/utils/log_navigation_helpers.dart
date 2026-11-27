import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../analysis/presentation/providers/analysis_logs_provider.dart';
import '../../../dashboard/data/repositories/dashboard_repository.dart';
import '../../../shared/providers/app_providers.dart';
import '../models/log_category.dart';
import '../providers/category_log_providers.dart';

void invalidateLocalDerivedData(WidgetRef ref) {
  ref.invalidate(dashboardSummaryProvider);
  ref.invalidate(localAlertsProvider);
  ref.invalidate(analysisLogsProvider);
  ref.invalidate(analysisLogSummaryProvider);
}

void handleLogSaveSuccess({
  required BuildContext context,
  required WidgetRef ref,
  required LogCategory category,
  required int? logId,
  required String message,
}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  ref.invalidate(categoryLogsListProvider(category));
  invalidateLocalDerivedData(ref);
  if (logId != null) {
    ref.invalidate(
      categoryLogDetailProvider(CategoryLogDetailArgs(category: category, id: logId)),
    );
    context.go(category.detailRoute(logId));
  } else {
    context.go(category.listRoute);
  }
}
