import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../../core/config/app_colors.dart';
import '../../../../../../core/config/app_radius.dart';
import '../../../../../../core/config/app_spacing.dart';

class LoginFeatureBarWidget extends StatelessWidget {
  const LoginFeatureBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    const items = [
      (LucideIcons.shieldCheck, 'Secure Access', 'Your data is protected'),
      (LucideIcons.cloudUpload, 'Offline Sync', 'Works offline, syncs when online'),
      (LucideIcons.bell, 'Smart Alerts', 'Get maintenance reminders'),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl.h),
      decoration: BoxDecoration(
        color: colors.navyCard,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.loginHint.withValues(alpha: 0.12)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: List.generate(items.length, (index) {
            final item = items[index];
            return Expanded(
              child: Row(
                children: [
                  if (index > 0)
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: colors.loginHint.withValues(alpha: 0.25),
                    ),
                  Expanded(
                    child: _FeatureItem(
                      icon: item.$1,
                      title: item.$2,
                      subtitle: item.$3,
                      colors: colors,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
      child: Column(
        children: [
          Icon(icon, color: colors.primaryGold, size: 24.sp),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: colors.primaryGold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 9.sp,
              color: colors.loginHint,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
