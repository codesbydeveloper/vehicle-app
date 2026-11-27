import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../data/models/analysis_filter_catalog.dart';

class AnalysisCategorySidebar extends StatelessWidget {
  const AnalysisCategorySidebar({
    super.key,
    required this.selectedCategoryId,
    required this.onCategorySelected,
  });

  final String selectedCategoryId;
  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final categories = AnalysisFilterCatalog.categories;

    return Container(
      width: 96.w,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm.w,
        vertical: AppSpacing.sm.h,
      ),
      decoration: BoxDecoration(
        color: colors.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < categories.length; index++) ...[
            if (index > 0) SizedBox(height: AppSpacing.xs.h),
            Builder(
              builder: (context) {
                final category = categories[index];
                final isSelected = category.id == selectedCategoryId;

                return Material(
                  color: isSelected
                      ? colors.primaryGold.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: InkWell(
                    onTap: () => onCategorySelected(category.id),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm.w,
                        vertical: 10.h,
                      ),
                      child: Text(
                        category.label,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption(colors).copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? colors.black : colors.grey700,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
