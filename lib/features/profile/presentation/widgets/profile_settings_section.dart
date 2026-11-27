import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/providers/auth_controller.dart';

class ProfileSettingsSection extends ConsumerWidget {
  const ProfileSettingsSection({
    super.key,
    required this.pushNotifications,
    required this.offlineSync,
    required this.onPushNotificationsChanged,
    required this.onOfflineSyncChanged,
    required this.onChangePassword,
  });

  final bool pushNotifications;
  final bool offlineSync;
  final ValueChanged<bool> onPushNotificationsChanged;
  final ValueChanged<bool> onOfflineSyncChanged;
  final VoidCallback onChangePassword;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: colors.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          _SwitchTile(
            icon: LucideIcons.bell,
            title: 'Push Notifications',
            value: pushNotifications,
            onChanged: onPushNotificationsChanged,
          ),
          _divider(colors),
          _SwitchTile(
            icon: LucideIcons.cloudDownload,
            title: 'Offline Sync',
            value: offlineSync,
            onChanged: onOfflineSyncChanged,
          ),
          _divider(colors),
          _MenuTile(
            icon: LucideIcons.lock,
            title: 'Change Password',
            onTap: onChangePassword,
          ),
          _divider(colors),
          _MenuTile(
            icon: LucideIcons.circleHelp,
            title: 'Help & Support',
            onTap: () {},
          ),
          _divider(colors),
          _MenuTile(
            icon: LucideIcons.info,
            title: 'About App',
            subtitle: 'v1.0.0',
            onTap: () {},
          ),
          _divider(colors),
          _MenuTile(
            icon: LucideIcons.logOut,
            title: 'Logout',
            titleColor: colors.error,
            onTap: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go(AppRoutes.login);
            },
          ),
        ],
      ),
    );
  }

  Widget _divider(AppColors colors) =>
      Divider(height: 1, indent: 56.w, color: colors.border);
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ListTile(
      leading: Icon(icon, size: 20.sp, color: colors.armyGreen),
      title: Text(title, style: AppTextStyles.bodyMedium(colors)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: colors.white,
        activeTrackColor: colors.armyGreen,
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.titleColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ListTile(
      leading: Icon(icon, size: 20.sp, color: titleColor ?? colors.armyGreen),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium(colors).copyWith(color: titleColor),
      ),
      subtitle: subtitle != null
          ? Text(subtitle!, style: AppTextStyles.caption(colors))
          : null,
      trailing: Icon(
        LucideIcons.chevronRight,
        size: 18.sp,
        color: colors.grey400,
      ),
      onTap: onTap,
    );
  }
}
