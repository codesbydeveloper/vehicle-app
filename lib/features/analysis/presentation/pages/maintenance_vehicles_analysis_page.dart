import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/widgets/app_bar/custom_app_bar.dart';
import '../../../shared/providers/app_providers.dart';
import '../../data/models/analysis_download_models.dart';
import '../../data/models/maintenance_analysis_models.dart';
import '../providers/maintenance_vehicles_provider.dart';
import '../widgets/analysis_download_bar.dart';
import '../widgets/maintenance_analysis_widgets.dart';

class MaintenanceVehiclesAnalysisPage extends ConsumerWidget {
  const MaintenanceVehiclesAnalysisPage({super.key});

  bool _hasDateFilter(MaintenanceAnalysisQuery query) {
    return query.fromDate != null || query.toDate != null;
  }

  void _applySearch(WidgetRef ref) {
    final draft = ref.read(maintenanceVehiclesDraftProvider);
    ref.read(maintenanceVehiclesAppliedQueryProvider.notifier).state = draft;
  }

  void _resetFilters(WidgetRef ref) {
    const cleared = MaintenanceAnalysisQuery(category: 'Vehicle');
    ref.read(maintenanceVehiclesDraftProvider.notifier).state = cleared;
    ref.read(maintenanceVehiclesAppliedQueryProvider.notifier).state = cleared;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final draft = ref.watch(maintenanceVehiclesDraftProvider);
    final appliedQuery = ref.watch(maintenanceVehiclesAppliedQueryProvider);
    final pendingDateSearch = _hasDateFilter(draft) && draft != appliedQuery;
    final reportAsync = appliedQuery == null || pendingDateSearch
        ? null
        : ref.watch(maintenanceVehiclesReportProvider(appliedQuery));

    return ColoredBox(
      color: colors.background,
      child: Column(
        children: [
          CustomHeaderImage(
            child: CustomAppBar(
              title: 'Maintenance Analysis - Vehicles',
              showMenu: true,
              onMenu: () =>
                  ref.read(mainScaffoldKeyProvider).currentState?.openDrawer(),
            ),
          ),
          Expanded(
            child: Transform.translate(
              offset: Offset(0, -20.h),
              child: Container(
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppRadius.xxl),
                  ),
                ),
                child: RefreshIndicator(
                  onRefresh: () async {
                    if (appliedQuery == null) return;
                    ref.invalidate(maintenanceVehiclesReportProvider(appliedQuery));
                    await ref.read(
                      maintenanceVehiclesReportProvider(appliedQuery).future,
                    );
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(
                      top: AppSpacing.lg.h,
                      bottom: AppSpacing.huge.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        MaintenanceAnalysisFilterBar(
                          filter: draft,
                          onFromDateChanged: (date) {
                            ref
                                .read(maintenanceVehiclesDraftProvider.notifier)
                                .state = draft.copyWith(fromDate: date);
                          },
                          onToDateChanged: (date) {
                            ref
                                .read(maintenanceVehiclesDraftProvider.notifier)
                                .state = draft.copyWith(toDate: date);
                          },
                          onSearch: () => _applySearch(ref),
                          onReset: () => _resetFilters(ref),
                        ),
                        SizedBox(height: AppSpacing.lg.h),
                        if (pendingDateSearch)
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg.w,
                            ),
                            child: const MaintenanceAnalysisEmptyPrompt(),
                          )
                        else if (appliedQuery == null || reportAsync == null)
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg.w,
                            ),
                            child: const MaintenanceAnalysisEmptyPrompt(),
                          )
                        else
                          reportAsync.when(
                            loading: () => const SizedBox(
                              height: 240,
                              child: Center(child: CircularProgressIndicator()),
                            ),
                            error: (error, _) => Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg.w,
                              ),
                              child: MaintenanceAnalysisErrorCard(
                                message: error.toString(),
                                onRetry: () => _applySearch(ref),
                              ),
                            ),
                            data: (report) => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                MaintenanceVehiclesReportContent(report: report),
                                AnalysisDownloadBar(
                                  enabled: true,
                                  buildRequest: (format) {
                                    return AnalysisDownloadRequest
                                        .fromMaintenanceQuery(
                                      format: format,
                                      query: appliedQuery,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
