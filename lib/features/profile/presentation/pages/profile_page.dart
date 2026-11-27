import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/widgets/app_bar/custom_app_bar.dart';
import '../../../shared/providers/app_providers.dart';
import '../providers/profile_controller.dart';
import '../widgets/change_password_dialog.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/profile_detail_card.dart';
import '../widgets/profile_header_widget.dart';
import '../widgets/profile_settings_section.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final profileState = ref.watch(profileControllerProvider);

    return ColoredBox(
      color: colors.background,
      child: Column(
        children: [
          CustomHeaderImage(
            child: CustomAppBar(
              title: 'Profile',
              showMenu: true,
              showNotification: false,
              onMenu: () =>
                  ref.read(mainScaffoldKeyProvider).currentState?.openDrawer(),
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
                child: profileState.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.lg.w),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(error.toString(), textAlign: TextAlign.center),
                          SizedBox(height: AppSpacing.md.h),
                          FilledButton(
                            onPressed: () =>
                                ref.read(profileControllerProvider.notifier).refresh(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  data: (profile) {
                    final userProfile = profile.toUserProfile();
                    return RefreshIndicator(
                      onRefresh: () =>
                          ref.read(profileControllerProvider.notifier).refresh(),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.only(
                          top: AppSpacing.lg.h,
                          bottom: AppSpacing.huge.h,
                        ),
                        child: Column(
                          children: [
                            ProfileHeaderWidget(
                              profile: userProfile,
                              onEdit: () => showEditProfileSheet(context, ref),
                            ).animate().fadeIn(),
                            SizedBox(height: AppSpacing.lg.h),
                            ProfileDetailCard(profile: userProfile)
                                .animate()
                                .fadeIn(delay: 100.ms),
                            SizedBox(height: AppSpacing.lg.h),
                            ProfileSettingsSection(
                              pushNotifications: profile.pushNotifications,
                              offlineSync: profile.offlineSync,
                              onPushNotificationsChanged: (value) async {
                                try {
                                  await ref
                                      .read(profileControllerProvider.notifier)
                                      .updateSettings(
                                        pushNotifications: value,
                                        offlineSync: profile.offlineSync,
                                      );
                                } catch (error) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(error.toString())),
                                    );
                                  }
                                }
                              },
                              onOfflineSyncChanged: (value) async {
                                try {
                                  await ref
                                      .read(profileControllerProvider.notifier)
                                      .updateSettings(
                                        pushNotifications: profile.pushNotifications,
                                        offlineSync: value,
                                      );
                                } catch (error) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(error.toString())),
                                    );
                                  }
                                }
                              },
                              onChangePassword: () => showChangePasswordDialog(context, ref),
                            ).animate().fadeIn(delay: 200.ms),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
