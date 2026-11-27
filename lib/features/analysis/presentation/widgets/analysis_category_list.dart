import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../shared/models/equipment_category.dart';
import '../providers/analysis_logs_provider.dart';

class AnalysisCategoryList extends ConsumerWidget {
  const AnalysisCategoryList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(analysisDraftProvider);
    final categories = EquipmentCategories.all;

    return SizedBox(
      height: 90.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => SizedBox(width: AppSpacing.md.w),
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = query.category == null;
            return _CategoryChip(
              label: 'All',
              icon: Icons.grid_view_rounded,
              isSelected: isSelected,
              onTap: () => _selectCategory(ref, clearCategory: true),
            );
          }

          final category = categories[index - 1];
          final isSelected = query.category == category.id;
          return _CategoryChip(
            label: category.label,
            icon: _iconFor(category.id),
            isSelected: isSelected,
            onTap: () => _selectCategory(ref, categoryId: category.id),
          );
        },
      ),
    );
  }

  void _selectCategory(
    WidgetRef ref, {
    String? categoryId,
    bool clearCategory = false,
  }) {
    final draft = ref.read(analysisDraftProvider);
    final updated = draft.copyWith(
      category: categoryId,
      clearCategory: clearCategory,
    );
    ref.read(analysisDraftProvider.notifier).state = updated;
    ref.read(analysisQueryProvider.notifier).state = updated.copyWith(page: 1);
  }

  IconData _iconFor(String id) {
    return switch (id) {
      'b_veh' => Icons.directions_car_filled_outlined,
      'ee_mech' => Icons.settings_outlined,
      'tcm' => Icons.radio_outlined,
      'opto' => Icons.center_focus_weak,
      'nsc' => Icons.shield_outlined,
      'small_arms' => Icons.sports_martial_arts_outlined,
      'gun' => Icons.adjust_outlined,
      _ => Icons.inventory_2_outlined,
    };
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 72.w,
        padding: EdgeInsets.all(AppSpacing.sm.w),
        decoration: BoxDecoration(
          color: isSelected ? colors.primaryGold : colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? colors.primaryGold : colors.border,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24.sp, color: colors.black),
            SizedBox(height: AppSpacing.xs.h),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption(colors).copyWith(
                fontWeight: FontWeight.w600,
                color: colors.black,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
