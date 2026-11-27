import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../../core/config/app_assets.dart';
import '../../../../../../core/config/app_colors.dart';
import '../../../../../../core/config/app_constants.dart';
import '../../../../../../core/config/app_spacing.dart';

class LoginHeaderWidget extends StatelessWidget {
  const LoginHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SizedBox(
      height: 300.h,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.headerBg,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: colors.navyBlue),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.1),
                  colors.navyBlue.withValues(alpha: 0.45),
                  colors.navyBlue,
                ],
                stops: const [0.0, 0.65, 1.0],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg.w,
              AppSpacing.xl.h,
              AppSpacing.lg.w,
              AppSpacing.lg.h,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LogoBadge(colors: colors),
                SizedBox(height: AppSpacing.lg.h),
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [colors.goldGradientStart, colors.goldGradientEnd],
                  ).createShader(bounds),
                  child: Text(
                    AppConstants.appName,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                      color: colors.white,
                      letterSpacing: 1.2,
                      height: 1.1,
                    ),
                  ),
                ).animate().fadeIn(duration: 400.ms),
                SizedBox(height: AppSpacing.sm.h),
                _BattalionDivider(colors: colors),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoBadge extends StatelessWidget {
  const _LogoBadge({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 116.w,
      height: 116.w,
      child: Image.asset(
        AppAssets.loginBg,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _LogoFallback(colors: colors),
      ),
    ).animate().scale(duration: 450.ms, curve: Curves.easeOutBack);
  }
}

class _LogoFallback extends StatelessWidget {
  const _LogoFallback({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.primaryGold, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.shield, color: colors.primaryGold, size: 36.sp),
          Text(
            '621',
            style: GoogleFonts.playfairDisplay(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: colors.primaryGold,
            ),
          ),
        ],
      ),
    );
  }
}

class _BattalionDivider extends StatelessWidget {
  const _BattalionDivider({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    Widget line() => Expanded(
          child: Container(
            height: 1,
            color: colors.primaryGold.withValues(alpha: 0.55),
          ),
        );

    return Row(
      children: [
        line(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
          child: Text(
            '★ ${AppConstants.battalion} ★',
            style: GoogleFonts.playfairDisplay(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: colors.primaryGold,
              letterSpacing: 0.4,
            ),
          ),
        ),
        line(),
      ],
    );
  }
}

class LoginSystemName extends StatelessWidget {
  const LoginSystemName({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.md.h, bottom: AppSpacing.lg.h),
      child: Text(
        AppConstants.systemName,
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          fontSize: 10.sp,
          fontWeight: FontWeight.w500,
          color: colors.loginHint,
          letterSpacing: 2.8,
          height: 1.4,
        ),
      ),
    );
  }
}
