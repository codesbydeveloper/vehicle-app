import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../config/app_assets.dart';
import '../../config/app_colors.dart';
import '../../config/app_constants.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';

class DrawerHeaderWidget extends StatelessWidget {
  const DrawerHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      color: colors.white,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg.w,
        AppSpacing.xxl.h,
        AppSpacing.lg.w,
        AppSpacing.lg.h,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _DrawerLogo(colors: colors),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.drawerTitle,
                  style: AppTextStyles.title(colors).copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  AppConstants.drawerSubtitle,
                  style: AppTextStyles.caption(colors).copyWith(
                    fontSize: 11.sp,
                    color: colors.grey600,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerLogo extends StatelessWidget {
  const _DrawerLogo({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52.w,
      height: 52.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.primaryGold.withValues(alpha: 0.5), width: 1.5),
      ),
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: AppConstants.loginLogoUrl,
          fit: BoxFit.cover,
          placeholder: (_, __) => Image.asset(
            AppAssets.logo,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _fallback(colors),
          ),
          errorWidget: (_, __, ___) => Image.asset(
            AppAssets.logo,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _fallback(colors),
          ),
        ),
      ),
    );
  }

  Widget _fallback(AppColors colors) {
    return Container(
      color: colors.grey100,
      child: Icon(LucideIcons.shield, color: colors.primaryGold, size: 26.sp),
    );
  }
}
