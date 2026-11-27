import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../config/app_colors.dart';
import '../../config/app_radius.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../../features/shared/models/equipment_category.dart';
import '../../../features/shared/providers/app_providers.dart';

class CategoryHorizontalList extends ConsumerWidget {
  const CategoryHorizontalList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(equipmentCategoriesProvider);
    final selected = ref.watch(selectedCategoryProvider);

    return SizedBox(
      height: 90.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
        itemCount: categories.length,
        separatorBuilder: (_, __) => SizedBox(width: AppSpacing.md.w),
        itemBuilder: (context, index) {
          final category = categories[index];
          return DashboardCategoryCard(
            category: category,
            isSelected: category.id == selected,
            onTap: () =>
                ref.read(selectedCategoryProvider.notifier).state = category.id,
          );
        },
      ),
    );
  }
}

class DashboardCategoryCard extends StatelessWidget {
  const DashboardCategoryCard({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final EquipmentCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  IconData _iconFor(String id) {
    return switch (id) {
      'b_veh' => LucideIcons.car,
      'ee_mech' => LucideIcons.settings,
      'tcm' => LucideIcons.radio,
      'opto' => LucideIcons.crosshair,
      'nsc' => LucideIcons.shield,
      'small_arms' => LucideIcons.swords,
      'gun' => LucideIcons.bomb,
      _ => LucideIcons.box,
    };
  }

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
            Icon(_iconFor(category.id), size: 24.sp, color: colors.black),
            SizedBox(height: AppSpacing.xs.h),
            Text(
              category.label,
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
