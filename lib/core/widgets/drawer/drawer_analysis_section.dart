import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../config/app_colors.dart';
import '../../config/app_radius.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../../features/analysis/presentation/models/analysis_tab.dart';

class DrawerAnalysisSection extends StatelessWidget {
  const DrawerAnalysisSection({
    super.key,
    required this.isExpanded,
    required this.currentRoute,
    required this.onToggle,
  });

  final bool isExpanded;
  final String currentRoute;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isAnalysisRoute = AnalysisTab.matchesRoute(currentRoute);

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
      child: Column(
        children: [
          Material(
            color: isAnalysisRoute && !isExpanded
                ? colors.drawerActiveBg
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg.w,
                  vertical: 14.h,
                ),
                child: Row(
                  children: [
                    Icon(LucideIcons.chartLine, size: 21.sp, color: colors.black),
                    SizedBox(width: AppSpacing.md.w),
                    Expanded(
                      child: Text(
                        'Analysis',
                        style: AppTextStyles.bodyMedium(colors).copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(
                      isExpanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                      size: 20.sp,
                      color: colors.grey600,
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _AnalysisSubMenu(currentRoute: currentRoute),
            crossFadeState:
                isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 280),
            sizeCurve: Curves.easeInOut,
          ),
        ],
      ),
    );
  }
}

class _AnalysisSubMenu extends StatelessWidget {
  const _AnalysisSubMenu({required this.currentRoute});

  final String currentRoute;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: AppSpacing.xs.h),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.sm.w,
        AppSpacing.md.h,
        AppSpacing.sm.w,
        AppSpacing.sm.h,
      ),
      decoration: BoxDecoration(
        color: colors.drawerSubMenuBg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: List.generate(AnalysisTab.all.length, (index) {
          final tab = AnalysisTab.all[index];
          final isLast = index == AnalysisTab.all.length - 1;
          final isActive = currentRoute == tab.route;

          return _AnalysisTimelineRow(
            label: tab.label,
            icon: tab.icon,
            isLast: isLast,
            isActive: isActive,
            onTap: () {
              Navigator.pop(context);
              context.go(tab.route);
            },
          );
        }),
      ),
    );
  }
}

class _AnalysisTimelineRow extends StatelessWidget {
  const _AnalysisTimelineRow({
    required this.label,
    required this.icon,
    required this.isLast,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isLast;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final lineColor = colors.success;

    return IntrinsicHeight(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 28.w,
                child: Column(
                  children: [
                    Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: BoxDecoration(
                        color: isActive ? lineColor : colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: lineColor, width: 2),
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: EdgeInsets.symmetric(vertical: 2.h),
                          color: lineColor.withValues(alpha: 0.55),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Icon(
                icon,
                size: 18.sp,
                color: isActive ? colors.success : colors.grey700,
              ),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    style: AppTextStyles.body(colors).copyWith(
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      color: isActive ? colors.success : colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
