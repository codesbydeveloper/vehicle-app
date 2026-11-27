import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/widgets/app_bar/custom_app_bar.dart';
import '../../../../core/widgets/cards/chart_card.dart';
import '../../../../core/widgets/cards/status_table_card.dart';
import '../../../dashboard/data/repositories/dashboard_repository.dart';
import '../../../shared/providers/app_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final summaryAsync = ref.watch(dashboardSummaryProvider);

    return ColoredBox(
      color: colors.background,
      child: Column(
        children: [
          CustomHeaderImage(
            child: CustomAppBar(
              title: 'Dashboard',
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
                child: summaryAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => _DashboardError(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(dashboardSummaryProvider),
                  ),
                  data: (summary) => RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(dashboardSummaryProvider);
                      await ref.read(dashboardSummaryProvider.future);
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(
                        top: AppSpacing.lg.h,
                        bottom: AppSpacing.huge.h,
                      ),
                      child: Column(
                        children: [
                          ChartCard(
                            title: 'Asset Holding Summary',
                            child: AssetHoldingChart(items: summary.assetHolding),
                          ).animate().fadeIn(delay: 100.ms),
                          SizedBox(height: AppSpacing.lg.h),
                          ChartCard(
                            title: 'Vehicles and Equipments Availability',
                            child: MissionReliabilityWidget(
                              status: summary.missionStatus,
                            ),
                          ).animate().fadeIn(delay: 200.ms),
                          SizedBox(height: AppSpacing.lg.h),
                          ServicingDueCard(
                            summary: summary.servicingDue,
                          ).animate().fadeIn(delay: 300.ms),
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

class _DashboardError extends StatelessWidget {
  const _DashboardError({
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
              'Failed to load dashboard',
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
