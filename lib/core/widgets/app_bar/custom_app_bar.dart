import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../config/app_assets.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';

class CustomHeaderImage extends StatelessWidget {
  const CustomHeaderImage({
    super.key,
    required this.child,
    this.height,
    this.showGradient = true,
  });

  final Widget child;
  final double? height;
  final bool showGradient;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      height: height ?? 180.h,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.headerBg,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: colors.armyGreen),
          ),
          if (showGradient)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.darkGreen.withValues(alpha: 0.3),
                    colors.darkGreen.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class NotificationButton extends StatelessWidget {
  const NotificationButton({super.key, this.onTap, this.showDot = true});

  final VoidCallback? onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: colors.armyGreen,
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(LucideIcons.bell, size: 20.sp, color: colors.white),
            if (showDot)
              Positioned(
                top: 10.h,
                right: 10.w,
                child: Container(
                  width: 8.w,
                  height: 8.w,
                  decoration: BoxDecoration(
                    color: colors.success,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.showBack = false,
    this.showMenu = false,
    this.showNotification = true,
    this.onBack,
    this.onMenu,
    this.onNotification,
  });

  final String title;
  final bool showBack;
  final bool showMenu;
  final bool showNotification;
  final VoidCallback? onBack;
  final VoidCallback? onMenu;
  final VoidCallback? onNotification;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg.w, AppSpacing.sm.h, AppSpacing.lg.w, AppSpacing.lg.h),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              icon: Icon(LucideIcons.arrowLeft, color: colors.white, size: 24.sp),
            )
          else if (showMenu)
            IconButton(
              onPressed: onMenu,
              icon: Icon(LucideIcons.menu, color: colors.white, size: 24.sp),
            )
          else
            SizedBox(width: 48.w),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.title(colors).copyWith(color: colors.white),
            ),
          ),
          if (showNotification)
            NotificationButton(onTap: onNotification)
          else
            SizedBox(width: 40.w),
        ],
      ),
    );
  }
}
