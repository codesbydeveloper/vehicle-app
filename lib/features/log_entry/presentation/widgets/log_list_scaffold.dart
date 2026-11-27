import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/widgets/app_bar/custom_app_bar.dart';
import '../../../../core/widgets/bottom_navigation/custom_bottom_navigation.dart';

class LogListScaffold extends StatelessWidget {
  const LogListScaffold({
    super.key,
    required this.title,
    required this.child,
    this.onAdd,
  });

  final String title;
  final VoidCallback? onAdd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          CustomHeaderImage(
            child: CustomAppBar(
              title: title,
              showBack: true,
              onBack: () => context.pop(),
            ),
          ),
          Expanded(
            child: Transform.translate(
              offset: Offset(0, -20.h),
              child: Container(
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: onAdd == null
          ? null
          : FloatingActionButton.extended(
              onPressed: onAdd,
              backgroundColor: colors.armyGreen,
              foregroundColor: colors.white,
              icon: const Icon(LucideIcons.plus),
              label: const Text('Add Log'),
            ),
      bottomNavigationBar: const CustomBottomNavigation(),
    );
  }
}

class LogDetailScaffold extends StatelessWidget {
  const LogDetailScaffold({
    super.key,
    required this.title,
    required this.child,
    this.onUpdate,
    this.onDelete,
    this.isDeleting = false,
    this.canManageData = true,
  });

  final String title;
  final Widget child;
  final VoidCallback? onUpdate;
  final VoidCallback? onDelete;
  final bool isDeleting;
  final bool canManageData;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          CustomHeaderImage(
            child: CustomAppBar(
              title: title,
              showBack: true,
              onBack: () => context.pop(),
            ),
          ),
          Expanded(
            child: Transform.translate(
              offset: Offset(0, -20.h),
              child: Container(
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: canManageData && onUpdate != null && onDelete != null
          ? SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg.w,
                  AppSpacing.sm.h,
                  AppSpacing.lg.w,
                  AppSpacing.md.h,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isDeleting ? null : onDelete,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.error,
                          side: BorderSide(color: colors.error),
                          minimumSize: Size.fromHeight(48.h),
                        ),
                        child: Text(isDeleting ? 'DELETING...' : 'DELETE'),
                      ),
                    ),
                    SizedBox(width: AppSpacing.md.w),
                    Expanded(
                      child: FilledButton(
                        onPressed: onUpdate,
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.armyGreen,
                          minimumSize: Size.fromHeight(48.h),
                        ),
                        child: const Text('UPDATE'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : const CustomBottomNavigation(),
    );
  }
}

class LogDetailFieldRow extends StatelessWidget {
  const LogDetailFieldRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: AppTextStyles.caption(colors)),
          ),
          Expanded(
            flex: 3,
            child: Text(value, style: AppTextStyles.bodyMedium(colors)),
          ),
        ],
      ),
    );
  }
}
