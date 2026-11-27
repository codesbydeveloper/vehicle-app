import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/helpers/category_mapper.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_bar/custom_app_bar.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/chips/analysis_widgets.dart';
import '../../../../core/widgets/textfields/app_text_field.dart';
import '../../../../core/widgets/textfields/form_fields.dart';
import '../../../shared/providers/app_providers.dart';
import '../../data/models/log_models.dart';
import '../providers/analysis_logs_provider.dart';
import '../widgets/analysis_category_list.dart';

class AnalysisPage extends ConsumerStatefulWidget {
  const AnalysisPage({super.key});

  @override
  ConsumerState<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends ConsumerState<AnalysisPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applySearch() {
    final draft = ref.read(analysisDraftProvider);
    ref.read(analysisQueryProvider.notifier).state = draft.copyWith(page: 1);
  }

  void _resetFilters() {
    _searchController.clear();
    const empty = LogsQuery();
    ref.read(analysisDraftProvider.notifier).state = empty;
    ref.read(analysisQueryProvider.notifier).state = empty;
  }

  void _applySort(String sort) {
    final draft = ref.read(analysisDraftProvider).copyWith(sort: sort);
    ref.read(analysisDraftProvider.notifier).state = draft;
    ref.read(analysisQueryProvider.notifier).state = draft.copyWith(page: 1);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final draft = ref.watch(analysisDraftProvider);
    final logsAsync = ref.watch(analysisLogsProvider);
    final summaryAsync = ref.watch(analysisLogSummaryProvider);

    return ColoredBox(
      color: colors.background,
      child: Column(
        children: [
          CustomHeaderImage(
            child: CustomAppBar(
              title: 'Analysis',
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
                child: logsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => _AnalysisError(
                    message: error.toString(),
                    onRetry: _applySearch,
                  ),
                  data: (result) => RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(analysisLogsProvider);
                      ref.invalidate(analysisLogSummaryProvider);
                      await ref.read(analysisLogsProvider.future);
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(
                        top: AppSpacing.lg.h,
                        bottom: AppSpacing.huge.h,
                      ),
                      child: Column(
                        children: [
                          const AnalysisCategoryList(),
                          SizedBox(height: AppSpacing.lg.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
                            child: Column(
                              children: [
                                SearchField(
                                  controller: _searchController,
                                  hint: 'Search logs',
                                  onChanged: (value) {
                                    ref.read(analysisDraftProvider.notifier).state =
                                        draft.copyWith(search: value);
                                  },
                                ),
                                SizedBox(height: AppSpacing.md.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: DropdownField(
                                        items: const ['All', 'Completed', 'Pending'],
                                        value: switch (draft.status) {
                                          'COMPLETED' => 'Completed',
                                          'PENDING' => 'Pending',
                                          _ => 'All',
                                        },
                                        hint: 'Status',
                                        onChanged: (value) {
                                          if (value == null) return;
                                          final status = switch (value) {
                                            'Completed' => 'COMPLETED',
                                            'Pending' => 'PENDING',
                                            _ => 'All',
                                          };
                                          ref.read(analysisDraftProvider.notifier).state =
                                              draft.copyWith(status: status);
                                        },
                                      ),
                                    ),
                                    SizedBox(width: AppSpacing.md.w),
                                    Expanded(
                                      child: DropdownField(
                                        items: const ['Latest', 'Oldest', 'A-Z', 'Z-A'],
                                        value: draft.sort,
                                        hint: 'Sort',
                                        onChanged: (value) {
                                          if (value == null) return;
                                          _applySort(value);
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: AppSpacing.md.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: DateField(
                                        label: 'Date From',
                                        value: draft.dateFrom,
                                        onDateSelected: (date) {
                                          ref.read(analysisDraftProvider.notifier).state =
                                              draft.copyWith(dateFrom: date);
                                        },
                                      ),
                                    ),
                                    SizedBox(width: AppSpacing.md.w),
                                    Expanded(
                                      child: DateField(
                                        label: 'Date To',
                                        value: draft.dateTo,
                                        onDateSelected: (date) {
                                          ref.read(analysisDraftProvider.notifier).state =
                                              draft.copyWith(dateTo: date);
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: AppSpacing.md.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: SecondaryButton(
                                        label: 'Reset',
                                        onPressed: _resetFilters,
                                      ),
                                    ),
                                    SizedBox(width: AppSpacing.md.w),
                                    Expanded(
                                      child: PrimaryButton(
                                        label: 'Search',
                                        onPressed: _applySearch,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: AppSpacing.lg.h),
                          summaryAsync.when(
                            loading: () => const SizedBox(
                              height: 80,
                              child: Center(child: CircularProgressIndicator()),
                            ),
                            error: (error, stackTrace) => const SizedBox.shrink(),
                            data: (summary) => SummaryCard(
                              total: summary.total,
                              fmc: summary.fmc,
                              pmc: summary.pmc,
                              nmc: summary.nmc,
                            ).animate().fadeIn(),
                          ),
                          if (result.logs.isEmpty)
                            Padding(
                              padding: EdgeInsets.all(AppSpacing.xl.w),
                              child: Text(
                                'No logs found',
                                style: AppTextStyles.bodyMedium(colors),
                              ),
                            )
                          else
                            ...result.toDateGroups().expand((group) sync* {
                              yield DateHeader(date: group.date, count: group.count);
                              for (final entry in group.logs) {
                                yield AnalysisListTile(
                                  entry: entry,
                                  onTap: () {
                                    final category =
                                        CategoryMapper.toLogCategory(entry.category);
                                    if (category == null) return;
                                    context.push(
                                      AppRoutes.logDetailRoute(
                                        category,
                                        int.parse(entry.id),
                                      ),
                                    );
                                  },
                                );
                              }
                            }),
                        ],
                      ),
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

class _AnalysisError extends StatelessWidget {
  const _AnalysisError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Failed to load logs',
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
      ),
    );
  }
}
