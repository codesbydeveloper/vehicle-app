import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/widgets/app_bar/custom_app_bar.dart';
import '../../../../core/widgets/chips/analysis_widgets.dart';
import '../../../shared/models/analysis_log.dart';
import '../providers/analysis_logs_provider.dart';

class LogDetailPage extends ConsumerWidget {
  const LogDetailPage({super.key, required this.logId});

  final int logId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final logAsync = ref.watch(logDetailProvider(logId));

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          CustomHeaderImage(
            height: 140.h,
            child: CustomAppBar(
              title: 'Log Details',
              showBack: true,
              showNotification: false,
              onBack: () => context.pop(),
            ),
          ),
          Expanded(
            child: logAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.lg.w),
                  child: Text(error.toString(), textAlign: TextAlign.center),
                ),
              ),
              data: (log) => SingleChildScrollView(
                padding: EdgeInsets.all(AppSpacing.lg.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(log.title, style: AppTextStyles.title(colors)),
                    SizedBox(height: AppSpacing.sm.h),
                    Text(
                      '${log.categoryLabel} • ${log.logType}',
                      style: AppTextStyles.caption(colors),
                    ),
                    SizedBox(height: AppSpacing.lg.h),
                    _DetailCard(
                      children: [
                        _DetailRow(label: 'Assigned To', value: log.assignedTo),
                        _DetailRow(label: 'Details', value: log.details),
                        _DetailRow(label: 'Mission Status', value: log.missionStatus),
                        _DetailRow(label: 'Workflow', value: log.workflowStatus),
                        _DetailRow(label: 'Log Date', value: log.logDate),
                        _DetailRow(label: 'Time', value: log.formattedTime),
                        _DetailRow(label: 'Date In', value: log.dateIn),
                        _DetailRow(label: 'Date Out', value: log.dateOut),
                      ],
                    ),
                    SizedBox(height: AppSpacing.lg.h),
                    Align(
                      alignment: Alignment.centerRight,
                      child: StatusChip(
                        status: log.workflowStatus.toUpperCase() == 'COMPLETED'
                            ? LogStatus.completed
                            : LogStatus.pending,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: colors.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Column(children: children),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110.w,
            child: Text(label, style: AppTextStyles.caption(colors)),
          ),
          Expanded(
            child: Text(value, style: AppTextStyles.bodyMedium(colors)),
          ),
        ],
      ),
    );
  }
}
