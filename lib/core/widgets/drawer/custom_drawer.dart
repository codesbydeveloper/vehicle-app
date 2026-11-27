import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../config/app_colors.dart';
import '../../config/app_radius.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../router/app_router.dart';
import '../../../features/auth/presentation/providers/auth_controller.dart';
import '../../../features/shared/providers/app_providers.dart';
import 'drawer_analysis_section.dart';
import 'drawer_header_widget.dart';
import 'drawer_log_entry_section.dart';
import 'drawer_menu_tile.dart';

class CustomDrawer extends ConsumerWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final logExpanded = ref.watch(logEntryExpandedProvider);
    final analysisExpanded = ref.watch(analysisExpandedProvider);
    final currentRoute = GoRouterState.of(context).uri.path;

    return Drawer(
      width: 0.82.sw,
      backgroundColor: colors.white,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DrawerHeaderWidget(),
            Divider(height: 1, color: colors.border.withValues(alpha: 0.6)),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md.w,
                  AppSpacing.lg.h,
                  AppSpacing.md.w,
                  AppSpacing.md.h,
                ),
                children: [
                  DrawerMenuTile(
                    icon: LucideIcons.house,
                    label: 'Dashboard',
                    isActive: currentRoute == AppRoutes.dashboard,
                    onTap: () {
                      Navigator.pop(context);
                      context.go(AppRoutes.dashboard);
                    },
                  ),
                  DrawerLogEntrySection(
                    isExpanded: logExpanded,
                    currentRoute: currentRoute,
                    onToggle: () => ref
                        .read(logEntryExpandedProvider.notifier)
                        .state = !logExpanded,
                  ),
                  DrawerAnalysisSection(
                    isExpanded: analysisExpanded,
                    currentRoute: currentRoute,
                    onToggle: () => ref
                        .read(analysisExpandedProvider.notifier)
                        .state = !analysisExpanded,
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md.w,
                0,
                AppSpacing.md.w,
                AppSpacing.lg.h,
              ),
              child: _LogoutButton(
                onTap: () async {
                  Navigator.pop(context);
                  await ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) context.go(AppRoutes.login);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: colors.error.withValues(alpha: 0.08),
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
              Icon(LucideIcons.logOut, color: colors.error, size: 21.sp),
              SizedBox(width: AppSpacing.md.w),
              Text(
                'Logout',
                style: AppTextStyles.bodyMedium(colors).copyWith(
                  color: colors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
