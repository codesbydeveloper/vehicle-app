import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../shared/providers/app_providers.dart';

class AlertFilterChips extends ConsumerWidget {
  const AlertFilterChips({super.key});

  static const _filters = ['All', 'Unread', 'Critical', 'Maintenance'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final selected = ref.watch(alertFilterProvider);

    return SizedBox(
      height: 36.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
        itemCount: _filters.length,
        separatorBuilder: (context, index) => SizedBox(width: AppSpacing.sm.w),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = selected == filter;
          return GestureDetector(
            onTap: () => ref.read(alertFilterProvider.notifier).state = filter,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w, vertical: AppSpacing.sm.h),
              decoration: BoxDecoration(
                color: isSelected ? colors.armyGreen : colors.cardColor,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(
                  color: isSelected ? colors.armyGreen : colors.border,
                ),
              ),
              child: Text(
                filter,
                style: AppTextStyles.caption(colors).copyWith(
                  color: isSelected ? colors.white : colors.grey600,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
