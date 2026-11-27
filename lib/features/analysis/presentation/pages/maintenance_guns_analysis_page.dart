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
import '../providers/maintenance_guns_provider.dart';
import '../widgets/analysis_download_bar.dart';
import '../widgets/maintenance_analysis_widgets.dart';

class MaintenanceGunsAnalysisPage extends ConsumerWidget {
  const MaintenanceGunsAnalysisPage({super.key});

  bool _hasDateFilter(MaintenanceAnalysisQuery query) {
    return query.fromDate != null || query.toDate != null;
  }

  void _applySearch(WidgetRef ref) {
    final draft = ref.read(maintenanceGunsDraftProvider);
    ref.read(maintenanceGunsAppliedQueryProvider.notifier).state = draft;
  }

  void _resetFilters(WidgetRef ref) {
    const cleared = MaintenanceAnalysisQuery(category: 'Gun');
    ref.read(maintenanceGunsDraftProvider.notifier).state = cleared;
    ref.read(maintenanceGunsAppliedQueryProvider.notifier).state = cleared;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final draft = ref.watch(maintenanceGunsDraftProvider);
    final appliedQuery = ref.watch(maintenanceGunsAppliedQueryProvider);
    final pendingDateSearch =
        _hasDateFilter(draft) && draft != appliedQuery;
    final reportAsync = appliedQuery == null || pendingDateSearch
        ? null
        : ref.watch(maintenanceGunsReportProvider(appliedQuery));

    return ColoredBox(
      color: colors.background,
      child: Column(
        children: [
          CustomHeaderImage(
            child: CustomAppBar(
              title: 'Maintenance Analysis - Guns',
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
                    ref.invalidate(maintenanceGunsReportProvider(appliedQuery));
                    await ref.read(
                      maintenanceGunsReportProvider(appliedQuery).future,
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
                            ref.read(maintenanceGunsDraftProvider.notifier).state =
                                draft.copyWith(fromDate: date);
                          },
                          onToDateChanged: (date) {
                            ref.read(maintenanceGunsDraftProvider.notifier).state =
                                draft.copyWith(toDate: date);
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
                                MaintenanceAnalysisReportContent(report: report),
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
