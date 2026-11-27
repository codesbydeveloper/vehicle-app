import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/widgets/app_bar/custom_app_bar.dart';
import '../../../../core/widgets/bottom_navigation/custom_bottom_navigation.dart';
import '../../../../core/widgets/buttons/app_button.dart';

class LogEntryScaffold extends StatelessWidget {
  const LogEntryScaffold({
    super.key,
    required this.title,
    required this.children,
    this.onSave,
    this.onCancel,
    this.saveLabel = 'SAVE LOG',
  });

  final String title;
  final List<Widget> children;
  final VoidCallback? onSave;
  final VoidCallback? onCancel;
  final String saveLabel;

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
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg.w,
                    AppSpacing.lg.h,
                    AppSpacing.lg.w,
                    AppSpacing.huge.h,
                  ),
                  child: Column(
                    children: [
                      ...children.map((c) => c.animate().fadeIn(duration: 300.ms)),
                      SizedBox(height: AppSpacing.lg.h),
                      Row(
                        children: [
                          Expanded(
                            child: SecondaryButton(
                              label: 'CANCEL',
                              onPressed: onCancel ?? () => context.pop(),
                            ),
                          ),
                          SizedBox(width: AppSpacing.md.w),
                          Expanded(
                            child: PrimaryButton(
                              label: saveLabel,
                              onPressed: onSave ?? () => context.pop(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavigation(),
    );
  }
}
