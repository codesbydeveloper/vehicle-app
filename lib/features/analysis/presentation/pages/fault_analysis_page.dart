import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/widgets/app_bar/custom_app_bar.dart';
import '../../../shared/providers/app_providers.dart';
import '../../data/models/analysis_download_models.dart';
import '../../data/models/analysis_filter_query.dart';
import '../providers/fault_analysis_provider.dart';
import '../widgets/analysis_filter_bar.dart';
import '../widgets/analysis_download_bar.dart';
import '../widgets/fault_analysis_widgets.dart';
import '../widgets/maintenance_analysis_widgets.dart';

class FaultAnalysisPage extends ConsumerWidget {
  const FaultAnalysisPage({super.key});

  void _applySearch(BuildContext context, WidgetRef ref) {
    final draft = ref.read(faultAnalysisDraftProvider);
    if (!draft.isComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category'),
        ),
      );
      return;
    }

    ref.read(faultAnalysisAppliedQueryProvider.notifier).state = draft;
  }

  void _resetFilters(WidgetRef ref) {
    ref.read(faultAnalysisDraftProvider.notifier).state =
        AnalysisFilterQuery.empty;
    ref.read(faultAnalysisAppliedQueryProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final draft = ref.watch(faultAnalysisDraftProvider);
    final appliedQuery = ref.watch(faultAnalysisAppliedQueryProvider);
    final reportAsync = appliedQuery == null
        ? null
        : ref.watch(faultAnalysisReportProvider(appliedQuery));

    return ColoredBox(
      color: colors.background,
      child: Column(
        children: [
          CustomHeaderImage(
            child: CustomAppBar(
              title: 'Fault Analysis',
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
                    ref.invalidate(faultAnalysisReportProvider(appliedQuery));
                    await ref.read(
                      faultAnalysisReportProvider(appliedQuery).future,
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
                        AnalysisFilterBar(
                          filter: draft,
                          onCategoryChanged: (categoryId) {
                            ref.read(faultAnalysisDraftProvider.notifier).state =
                                draft.copyWith(
                              categoryId: categoryId,
                              clearCategory: categoryId == null,
                              clearSubCategory: true,
                            );
                          },
                          onSubCategoryChanged: (value) {
                            ref.read(faultAnalysisDraftProvider.notifier).state =
                                draft.copyWith(
                              subCategory: value,
                              clearSubCategory: value == null,
                            );
                          },
                          onFromDateChanged: (date) {
                            ref.read(faultAnalysisDraftProvider.notifier).state =
                                draft.copyWith(fromDate: date);
                          },
                          onToDateChanged: (date) {
                            ref.read(faultAnalysisDraftProvider.notifier).state =
                                draft.copyWith(toDate: date);
                          },
                          onSearch: () => _applySearch(context, ref),
                          onReset: () => _resetFilters(ref),
                        ),
                        SizedBox(height: AppSpacing.lg.h),
                        if (appliedQuery == null || reportAsync == null)
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg.w,
                            ),
                            child: const _FaultAnalysisEmptyPrompt(),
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
                                onRetry: () => _applySearch(context, ref),
                              ),
                            ),
                            data: (report) => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                FaultAnalysisReportContent(report: report),
                                AnalysisDownloadBar(
                                  enabled: true,
                                  buildRequest: (format) {
                                    return AnalysisDownloadRequest.fromFilterQuery(
                                      reportType: AnalysisReportType.fault,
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

class _FaultAnalysisEmptyPrompt extends StatelessWidget {
  const _FaultAnalysisEmptyPrompt();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.xl.w),
      decoration: BoxDecoration(
        color: colors.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        'Select a category and tap Search. Sub category and dates are optional.',
        textAlign: TextAlign.center,
        style: AppTextStyles.bodyMedium(colors),
      ),
    );
  }
}
