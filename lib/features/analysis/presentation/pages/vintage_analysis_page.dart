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
import '../providers/vintage_analysis_provider.dart';
import '../widgets/analysis_download_bar.dart';
import '../widgets/maintenance_analysis_widgets.dart';
import '../widgets/vintage_analysis_widgets.dart';

class VintageAnalysisPage extends ConsumerWidget {
  const VintageAnalysisPage({super.key});

  void _applySearch(BuildContext context, WidgetRef ref) {
    final draft = ref.read(vintageAnalysisDraftProvider);
    if (!draft.isComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category'),
        ),
      );
      return;
    }

    ref.read(vintageAnalysisAppliedQueryProvider.notifier).state = draft;
  }

  void _resetFilters(WidgetRef ref) {
    ref.read(vintageAnalysisDraftProvider.notifier).state =
        AnalysisFilterQuery.empty;
    ref.read(vintageAnalysisAppliedQueryProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final draft = ref.watch(vintageAnalysisDraftProvider);
    final appliedQuery = ref.watch(vintageAnalysisAppliedQueryProvider);
    final reportAsync = appliedQuery == null
        ? null
        : ref.watch(vintageAnalysisReportProvider(appliedQuery));

    return ColoredBox(
      color: colors.background,
      child: Column(
        children: [
          CustomHeaderImage(
            child: CustomAppBar(
              title: 'Vintage Analysis',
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
                    ref.invalidate(vintageAnalysisReportProvider(appliedQuery));
                    await ref.read(
                      vintageAnalysisReportProvider(appliedQuery).future,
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
                        VintageAnalysisFilterBar(
                          filter: draft,
                          onCategoryChanged: (categoryId) {
                            ref.read(vintageAnalysisDraftProvider.notifier).state =
                                draft.copyWith(
                              categoryId: categoryId,
                              clearCategory: categoryId == null,
                              clearSubCategory: true,
                            );
                          },
                          onSubCategoryChanged: (value) {
                            ref.read(vintageAnalysisDraftProvider.notifier).state =
                                draft.copyWith(
                              subCategory: value,
                              clearSubCategory: value == null,
                            );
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
                            child: _EmptyReportPrompt(colors: colors),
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
                                VintageAnalysisReportContent(report: report),
                                AnalysisDownloadBar(
                                  enabled: true,
                                  buildRequest: (format) {
                                    return AnalysisDownloadRequest.fromFilterQuery(
                                      reportType: AnalysisReportType.vintage,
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
        'Select a category and tap Search. Sub category is optional.',
        textAlign: TextAlign.center,
        style: AppTextStyles.bodyMedium(colors),
      ),
    );
  }
}
