import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../../features/auth/presentation/providers/user_permissions_provider.dart';
import '../../../features/log_entry/presentation/models/log_category.dart';
import '../../router/app_router.dart';
import '../../../features/shared/providers/app_providers.dart';

class CustomBottomNavigation extends ConsumerWidget { 
  const CustomBottomNavigation({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final currentIndex = ref.watch(bottomNavIndexProvider);
    final canManageData = ref.watch(canManageDataProvider);

    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: colors.armyGreen,
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Row(
            children: [
              Expanded(
                child: _NavItem(
                  icon: LucideIcons.house,
                  label: 'Dashboard',
                  isActive: currentIndex == 0,
                  onTap: () {
                    ref.read(bottomNavIndexProvider.notifier).state = 0;
                    context.go(AppRoutes.dashboard);
                  },
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: LucideIcons.clipboardList,
                  label: 'Logs',
                  isActive: currentIndex == 1,
                  onTap: () {
                    ref.read(bottomNavIndexProvider.notifier).state = 1;
                    context.go(AppRoutes.analysis);
                  },
                ),
              ),
              if (canManageData) SizedBox(width: 72.w),
              Expanded(
                child: _NavItem(
                  icon: LucideIcons.bell,
                  label: 'Alerts',
                  isActive: currentIndex == 2,
                  onTap: () {
                    ref.read(bottomNavIndexProvider.notifier).state = 2;
                    context.go(AppRoutes.alerts);
                  },
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: LucideIcons.user,
                  label: 'Profile',
                  isActive: currentIndex == 3,
                  onTap: () {
                    ref.read(bottomNavIndexProvider.notifier).state = 3;
                    context.go(AppRoutes.profile);
                  },
                ),
              ),
            ],
          ),
          if (canManageData)
            Positioned(
              top: -20.h,
              child: _AddLogButton(
                onTap: () => _showAddLogSheet(context),
              ),
            ),
        ],
      ),
    );
  }

  void _showAddLogSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) => const _AddLogSheet(),
    );
  }
}

class _AddLogButton extends StatelessWidget {
  const _AddLogButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.goldGradientStart, colors.goldGradientEnd],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: colors.shadow,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(LucideIcons.plus, size: 28.sp, color: colors.black),
          ),
          SizedBox(height: 4.h),
          Text(
            'Add Log',
            style: AppTextStyles.caption(colors).copyWith(color: colors.white),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final color = isActive ? colors.white : colors.grey400;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22.sp, color: color),
              SizedBox(height: 4.h),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption(colors).copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddLogSheet extends StatelessWidget {
  const _AddLogSheet();

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Vehicle Log', AppRoutes.logAddRoute(LogCategory.vehicle)),
      ('EE Mech Log', AppRoutes.logAddRoute(LogCategory.eeMech)),
      ('TCM Log', AppRoutes.logAddRoute(LogCategory.tcm)),
      ('OPTO Log', AppRoutes.logAddRoute(LogCategory.opto)),
      ('NSC Log', AppRoutes.logAddRoute(LogCategory.nsc)),
      ('Small Arms Log', AppRoutes.logAddRoute(LogCategory.smallArms)),
      ('Gun Log', AppRoutes.logAddRoute(LogCategory.gun)),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.lg.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Log Entry', style: AppTextStyles.title(context.appColors)),
            SizedBox(height: AppSpacing.md.h),
            ...items.map(
              (item) => ListTile(
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                title: Text(item.$1),
                trailing: const Icon(LucideIcons.chevronRight),
                onTap: () {
                  Navigator.pop(context);
                  context.push(item.$2);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
