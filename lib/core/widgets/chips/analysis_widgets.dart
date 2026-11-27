import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../config/app_colors.dart';
import '../../config/app_radius.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../extensions/context_extensions.dart';
import '../../../features/shared/models/analysis_log.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final LogStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isCompleted = status == LogStatus.completed;
    final bg = isCompleted ? colors.success.withValues(alpha: 0.15) : colors.warning.withValues(alpha: 0.15);
    final fg = isCompleted ? colors.success : colors.warning;
    final label = isCompleted ? 'Completed' : 'Pending';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption(colors).copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class DateHeader extends StatelessWidget {
  const DateHeader({super.key, required this.date, required this.count});

  final DateTime date;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg.w, AppSpacing.lg.h, AppSpacing.lg.w, AppSpacing.sm.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(date.displayDate, style: AppTextStyles.bodyMedium(colors)),
          Text('$count Logs', style: AppTextStyles.caption(colors)),
        ],
      ),
    );
  }
}

class AnalysisListTile extends StatelessWidget {
  const AnalysisListTile({super.key, required this.entry, this.onTap});

  final AnalysisLogEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return LogTile(entry: entry, onTap: onTap);
  }
}

class LogTile extends StatelessWidget {
  const LogTile({super.key, required this.entry, this.onTap});

  final AnalysisLogEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w, vertical: AppSpacing.sm.h),
      padding: EdgeInsets.all(AppSpacing.md.w),
      decoration: BoxDecoration(
        color: colors.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: colors.grey200,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(LucideIcons.truck, color: colors.grey500, size: 28.sp),
          ),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(entry.title, style: AppTextStyles.bodyMedium(colors)),
                    Text(entry.time, style: AppTextStyles.caption(colors)),
                  ],
                ),
                Text(
                  '${entry.logType} • ${entry.personnel}',
                  style: AppTextStyles.caption(colors),
                ),
                if (entry.detail1.isNotEmpty)
                  Text(entry.detail1, style: AppTextStyles.caption(colors)),
                if (entry.detail2.isNotEmpty)
                  Text(entry.detail2, style: AppTextStyles.caption(colors)),
                SizedBox(height: AppSpacing.sm.h),
                Align(
                  alignment: Alignment.centerRight,
                  child: StatusChip(status: entry.status),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.total,
    required this.fmc,
    required this.pmc,
    required this.nmc,
  });

  final int total;
  final int fmc;
  final int pmc;
  final int nmc;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg.h),
      decoration: BoxDecoration(
        color: colors.summaryCream,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.primaryGold.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          _SummaryItem(icon: LucideIcons.fileText, label: 'TOTAL', value: total, color: colors.black),
          _divider(colors),
          _SummaryItem(icon: LucideIcons.circleCheck, label: 'FMC', value: fmc, color: colors.fmcGreen),
          _divider(colors),
          _SummaryItem(icon: LucideIcons.shield, label: 'PMC', value: pmc, color: colors.pmcOrange),
          _divider(colors),
          _SummaryItem(icon: LucideIcons.shieldX, label: 'NMC', value: nmc, color: colors.nmcRed),
        ],
      ),
    );
  }

  Widget _divider(AppColors colors) => Container(
        width: 1,
        height: 40.h,
        color: colors.border,
      );
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20.sp, color: color),
          SizedBox(height: 4.h),
          Text(label, style: AppTextStyles.caption(colors)),
          Text(
            value.toString(),
            style: AppTextStyles.bodyMedium(colors).copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
