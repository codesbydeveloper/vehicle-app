import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_spacing.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/textfields/form_fields.dart';
import '../../data/models/analysis_filter_catalog.dart';
import '../../data/models/analysis_filter_query.dart';

class AnalysisFilterBar extends StatelessWidget {
  const AnalysisFilterBar({
    super.key,
    required this.filter,
    required this.onCategoryChanged,
    required this.onSubCategoryChanged,
    required this.onFromDateChanged,
    required this.onToDateChanged,
    required this.onSearch,
    this.onReset,
  });

  final AnalysisFilterQuery filter;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onSubCategoryChanged;
  final ValueChanged<DateTime> onFromDateChanged;
  final ValueChanged<DateTime> onToDateChanged;
  final VoidCallback onSearch;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final categories = AnalysisFilterCatalog.categories;
    final categoryLabels = categories.map((category) => category.label).toList();
    String? selectedCategoryLabel;
    if (filter.categoryId != null) {
      for (final category in categories) {
        if (category.id == filter.categoryId) {
          selectedCategoryLabel = category.label;
          break;
        }
      }
    }
    final subCategories = filter.categoryId == null
        ? const <String>[]
        : AnalysisFilterCatalog.subCategoriesFor(filter.categoryId!);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownField(
                  label: 'Category',
                  items: categoryLabels,
                  value: selectedCategoryLabel,
                  hint: 'Select category',
                  onChanged: (label) {
                    if (label == null) {
                      onCategoryChanged(null);
                      return;
                    }
                    final category = categories.firstWhere(
                      (item) => item.label == label,
                    );
                    onCategoryChanged(category.id);
                  },
                ),
              ),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: DropdownField(
                  label: 'Sub Category',
                  items: subCategories,
                  value: subCategories.contains(filter.subCategory)
                      ? filter.subCategory
                      : null,
                  hint: 'Select sub category',
                  enabled: filter.categoryId != null,
                  onChanged: onSubCategoryChanged,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md.h),
          Row(
            children: [
              Expanded(
                child: DateField(
                  label: 'Date From',
                  value: filter.fromDate,
                  onDateSelected: onFromDateChanged,
                ),
              ),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: DateField(
                  label: 'Date To',
                  value: filter.toDate,
                  onDateSelected: onToDateChanged,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md.h),
          Row(
            children: [
              if (onReset != null) ...[
                Expanded(
                  child: SecondaryButton(
                    label: 'Reset',
                    onPressed: onReset,
                  ),
                ),
                SizedBox(width: AppSpacing.md.w),
              ],
              Expanded(
                child: PrimaryButton(
                  label: 'Search',
                  onPressed: onSearch,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
