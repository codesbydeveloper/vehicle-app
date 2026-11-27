import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';

class AlertsSummaryBanner extends StatelessWidget {
  const AlertsSummaryBanner({
    super.key,
    required this.total,
    required this.unread,
    required this.critical,
  });

  final int total;
  final int unread;
  final int critical;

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
          _SummaryItem(icon: LucideIcons.bell, label: 'TOTAL', value: total, color: colors.black),
          _divider(colors),
          _SummaryItem(icon: LucideIcons.mail, label: 'UNREAD', value: unread, color: colors.primaryGold),
          _divider(colors),
          _SummaryItem(icon: LucideIcons.triangleAlert, label: 'CRITICAL', value: critical, color: colors.error),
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
