import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../config/app_colors.dart';
import '../../config/app_radius.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';

class DrawerMenuTile extends StatelessWidget {
  const DrawerMenuTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final activeColor = colors.success;

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
      child: Material(
        color: isActive ? colors.drawerActiveBg : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg.w,
              vertical: 14.h,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 21.sp,
                  color: isActive ? activeColor : colors.black,
                ),
                SizedBox(width: AppSpacing.md.w),
                Expanded(
                  child: Text(
                    label,
                    style: AppTextStyles.bodyMedium(colors).copyWith(
                      color: isActive ? activeColor : colors.black,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
