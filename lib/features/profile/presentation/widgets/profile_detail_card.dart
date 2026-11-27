import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../shared/models/user_profile.dart';

class ProfileDetailCard extends StatelessWidget {
  const ProfileDetailCard({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: colors.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          _DetailRow(icon: LucideIcons.idCard, label: 'Service No.', value: profile.serviceNumber),
          _divider(colors),
          _DetailRow(icon: LucideIcons.mail, label: 'Email', value: profile.email),
          _divider(colors),
          _DetailRow(icon: LucideIcons.phone, label: 'Phone', value: profile.phone),
        ],
      ),
    );
  }

  Widget _divider(AppColors colors) => Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
        child: Divider(height: 1, color: colors.border),
      );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: [
        Icon(icon, size: 18.sp, color: colors.armyGreen),
        SizedBox(width: AppSpacing.md.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption(colors)),
              Text(value, style: AppTextStyles.bodyMedium(colors)),
            ],
          ),
        ),
      ],
    );
  }
}
