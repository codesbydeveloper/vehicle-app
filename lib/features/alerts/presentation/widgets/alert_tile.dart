import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../shared/models/alert_item.dart';

class AlertTile extends StatelessWidget {
  const AlertTile({super.key, required this.alert});

  final AlertItem alert;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final iconData = _iconForType(alert.type);
    final iconColor = _colorForType(alert.type, colors);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w, vertical: AppSpacing.sm.h),
      padding: EdgeInsets.all(AppSpacing.md.w),
      decoration: BoxDecoration(
        color: alert.isRead ? colors.cardColor : colors.summaryCream,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: alert.isRead ? colors.border : colors.primaryGold.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(iconData, size: 22.sp, color: iconColor),
          ),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        alert.title,
                        style: AppTextStyles.bodyMedium(colors).copyWith(
                          fontWeight: alert.isRead ? FontWeight.w500 : FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!alert.isRead)
                      Container(
                        width: 8.w,
                        height: 8.w,
                        decoration: BoxDecoration(
                          color: colors.primaryGold,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(alert.message, style: AppTextStyles.caption(colors)),
                SizedBox(height: AppSpacing.sm.h),
                Row(
                  children: [
                    _PriorityBadge(priority: alert.priority),
                    SizedBox(width: AppSpacing.sm.w),
                    Text(alert.equipmentLabel, style: AppTextStyles.caption(colors)),
                    const Spacer(),
                    Text(alert.time, style: AppTextStyles.caption(colors)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForType(AlertType type) {
    return switch (type) {
      AlertType.maintenance => LucideIcons.wrench,
      AlertType.mission => LucideIcons.shieldAlert,
      AlertType.system => LucideIcons.bell,
      AlertType.critical => LucideIcons.triangleAlert,
    };
  }

  Color _colorForType(AlertType type, AppColors colors) {
    return switch (type) {
      AlertType.maintenance => colors.warning,
      AlertType.mission => colors.pmcOrange,
      AlertType.system => colors.armyGreen,
      AlertType.critical => colors.error,
    };
  }
}

class _PriorityBadge extends StatelessWidget {
  const _PriorityBadge({required this.priority});

  final AlertPriority priority;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (label, color) = switch (priority) {
      AlertPriority.high => ('High', colors.error),
      AlertPriority.medium => ('Medium', colors.warning),
      AlertPriority.low => ('Low', colors.success),
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption(colors).copyWith(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 10.sp,
        ),
      ),
    );
  }
}
