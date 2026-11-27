import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/widgets/app_bar/custom_app_bar.dart';
import '../../../shared/providers/app_providers.dart';

class AnalysisPlaceholderPage extends ConsumerWidget {
  const AnalysisPlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;

    return ColoredBox(
      color: colors.background,
      child: Column(
        children: [
          CustomHeaderImage(
            child: CustomAppBar(
              title: title,
              showMenu: true,
              onMenu: () =>
                  ref.read(mainScaffoldKeyProvider).currentState?.openDrawer(),
            ),
          ),
          Expanded(
            child: Transform.translate(
              offset: Offset(0, -20.h),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppRadius.xxl),
                  ),
                ),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xl.w),
                    child: Text(
                      '$title coming soon.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium(colors),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
