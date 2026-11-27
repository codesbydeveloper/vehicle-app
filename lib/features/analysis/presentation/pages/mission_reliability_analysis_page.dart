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
import '../providers/mission_reliability_provider.dart';
import '../widgets/analysis_download_bar.dart';
import '../widgets/analysis_filter_bar.dart';
import '../widgets/mission_reliability_widgets.dart';

class MissionReliabilityAnalysisPage extends ConsumerWidget {
  const MissionReliabilityAnalysisPage({super.key});

  void _applySearch(BuildContext context, WidgetRef ref) {
    final draft = ref.read(missionReliabilityDraftProvider);
    if (!draft.isComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category'),
        ),
      );
      return;
    }

    ref.read(missionReliabilityAppliedQueryProvider.notifier).state = draft;
  }

  void _resetFilters(WidgetRef ref) {
    ref.read(missionReliabilityDraftProvider.notifier).state =
        AnalysisFilterQuery.empty;
    ref.read(missionReliabilityAppliedQueryProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final draft = ref.watch(missionReliabilityDraftProvider);
    final appliedQuery = ref.watch(missionReliabilityAppliedQueryProvider);
    final reportAsync = appliedQuery == null
        ? null
        : ref.watch(missionReliabilityReportProvider(appliedQuery));

    return ColoredBox(
      color: colors.background,
      child: Column(
        children: [
          CustomHeaderImage(
            child: CustomAppBar(
              title: 'Mission Reliability Analysis',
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
                    ref.invalidate(missionReliabilityReportProvider(appliedQuery));
                    await ref.read(
                      missionReliabilityReportProvider(appliedQuery).future,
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
                            ref
                                .read(missionReliabilityDraftProvider.notifier)
                                .state = draft.copyWith(
                              categoryId: categoryId,
                              clearCategory: categoryId == null,
                              clearSubCategory: true,
                            );
                          },
                          onSubCategoryChanged: (value) {
                            ref
                                .read(missionReliabilityDraftProvider.notifier)
                                .state = draft.copyWith(
                              subCategory: value,
                              clearSubCategory: value == null,
                            );
                          },
                          onFromDateChanged: (date) {
                            ref
                                .read(missionReliabilityDraftProvider.notifier)
                                .state = draft.copyWith(fromDate: date);
                          },
                          onToDateChanged: (date) {
                            ref
                                .read(missionReliabilityDraftProvider.notifier)
                                .state = draft.copyWith(toDate: date);
                          },
                          onSearch: () => _applySearch(context, ref),
                          onReset: () => _resetFilters(ref),
                        ),
                        SizedBox(height: AppSpacing.lg.h),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg.w,
                          ),
                          child: appliedQuery == null || reportAsync == null
                              ? _EmptyReportPrompt(colors: colors)
                              : reportAsync.when(
                                  loading: () => const SizedBox(
                                    height: 180,
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  ),
                                  error: (error, _) => _MissionReliabilityError(
                                    message: error.toString(),
                                    onRetry: () => _applySearch(context, ref),
                                  ),
                                  data: (report) =>
                                      MissionReliabilityChartCard(report: report),
                                ),
                        ),
                        SizedBox(height: AppSpacing.lg.h),
                        if (appliedQuery != null && reportAsync != null)
                          reportAsync.when(
                            loading: () => const SizedBox.shrink(),
                            error: (_, __) => const SizedBox.shrink(),
                            data: (report) => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SpareConsumptionCard(
                                  items: report.spareConsumption,
                                  category: report.category,
                                  subCategory: report.subCategory,
                                  fromDate: report.fromDate,
                                  toDate: report.toDate,
                                ),
                                AnalysisDownloadBar(
                                  enabled: true,
                                  buildRequest: (format) {
                                    return AnalysisDownloadRequest.fromFilterQuery(
                                      reportType:
                                          AnalysisReportType.missionReliability,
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

class _EmptyReportPrompt extends StatelessWidget {
  const _EmptyReportPrompt({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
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

class _MissionReliabilityError extends StatelessWidget {
  const _MissionReliabilityError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Failed to load report',
            style: AppTextStyles.title(colors),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            message,
            style: AppTextStyles.caption(colors),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.lg.h),
          FilledButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
