import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/helpers/app_decorations.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/textfields/form_fields.dart';
import '../../data/models/analysis_filter_catalog.dart';
import '../../data/models/analysis_filter_query.dart';
import '../../data/models/vintage_analysis_models.dart';

class VintageAnalysisFilterBar extends StatelessWidget {
  const VintageAnalysisFilterBar({
    super.key,
    required this.filter,
    required this.onCategoryChanged,
    required this.onSubCategoryChanged,
    required this.onSearch,
    this.onReset,
  });

  final AnalysisFilterQuery filter;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onSubCategoryChanged;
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

class VintageAnalysisReportContent extends StatelessWidget {
  const VintageAnalysisReportContent({super.key, required this.report});

  final VintageAnalysisReport report;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VintageAnalysisChartCard(
            title: report.chartTitle,
            items: report.vintageAnalysis,
          ),
          SizedBox(height: AppSpacing.md.h),
          if (report.isBVehCategory && report.hasAlertClassV) ...[
            VintageAlertClassCard(alert: report.alertClassV),
            SizedBox(height: AppSpacing.md.h),
          ] else if (!report.isBVehCategory) ...[
            VintageBerCountCard(count: report.totalBER),
            SizedBox(height: AppSpacing.md.h),
          ],
          VintageEquipmentListCard(items: report.equipmentList),
        ],
      ),
    );
  }
}

class VintageAnalysisChartCard extends StatelessWidget {
  const VintageAnalysisChartCard({
    super.key,
    required this.title,
    required this.items,
  });

  final String title;
  final List<VintageYearCount> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: AppDecorations.card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.sectionTitle(colors)),
          SizedBox(height: AppSpacing.lg.h),
          if (items.isEmpty)
            SizedBox(
              height: 160.h,
              child: Center(
                child: Text(
                  'No vintage analysis data',
                  style: AppTextStyles.bodyMedium(colors),
                ),
              ),
            )
          else
            SizedBox(
              height: 200.h,
              child: _VintageBarChart(items: items, colors: colors),
            ),
        ],
      ),
    );
  }
}

class _VintageBarChart extends StatelessWidget {
  const _VintageBarChart({
    required this.items,
    required this.colors,
  });

  final List<VintageYearCount> items;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final maxCount = items.map((e) => e.count).fold(0, (a, b) => a > b ? a : b);
    final maxY = maxCount == 0 ? 4.0 : maxCount.toDouble() + 2;

    return BarChart(
      BarChartData(
        maxY: maxY,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          enabled: false,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => Colors.transparent,
            tooltipPadding: EdgeInsets.zero,
            tooltipMargin: 4,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                rod.toY.toInt().toString().padLeft(2, '0'),
                AppTextStyles.caption(colors).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= items.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Text(
                    items[index].year.toString(),
                    style: AppTextStyles.caption(colors),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(items.length, (index) {
          final item = items[index];
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: item.count.toDouble(),
                color: colors.armyGreen,
                width: 22.w,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
            showingTooltipIndicators: [0],
          );
        }),
      ),
    );
  }
}

class VintageBerCountCard extends StatelessWidget {
  const VintageBerCountCard({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg.w,
        vertical: AppSpacing.md.h,
      ),
      decoration: AppDecorations.card(colors),
      child: Row(
        children: [
          Text(
            'BER',
            style: AppTextStyles.bodyMedium(colors),
          ),
          SizedBox(width: AppSpacing.sm.w),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md.w,
              vertical: AppSpacing.xs.h,
            ),
            decoration: BoxDecoration(
              color: colors.white,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: colors.border),
            ),
            child: Text(
              count.toString().padLeft(2, '0'),
              style: AppTextStyles.title(colors),
            ),
          ),
        ],
      ),
    );
  }
}

class VintageAlertClassCard extends StatelessWidget {
  const VintageAlertClassCard({super.key, required this.alert});

  final VintageAlertClassV alert;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: AppDecorations.card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (alert.message.isNotEmpty) ...[
            Text(
              alert.message,
              style: AppTextStyles.bodyMedium(colors).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: AppSpacing.md.h),
          ],
          if (alert.vintage.label.isNotEmpty)
            _AlertMetricRow(metric: alert.vintage, colors: colors),
          if (alert.mileage.label.isNotEmpty) ...[
            SizedBox(height: AppSpacing.sm.h),
            _AlertMetricRow(metric: alert.mileage, colors: colors),
          ],
        ],
      ),
    );
  }
}

class _AlertMetricRow extends StatelessWidget {
  const _AlertMetricRow({
    required this.metric,
    required this.colors,
  });

  final VintageAlertMetric metric;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            metric.label,
            style: AppTextStyles.caption(colors),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md.w,
            vertical: AppSpacing.xs.h,
          ),
          decoration: BoxDecoration(
            color: colors.white,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: colors.border),
          ),
          child: Text(
            metric.count.toString().padLeft(2, '0'),
            style: AppTextStyles.bodyMedium(colors).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class VintageEquipmentListCard extends StatelessWidget {
  const VintageEquipmentListCard({super.key, required this.items});

  final List<VintageEquipmentItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: AppDecorations.card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Registered No.', style: AppTextStyles.sectionTitle(colors)),
          SizedBox(height: AppSpacing.md.h),
          if (items.isEmpty)
            Text(
              'No equipment found',
              style: AppTextStyles.bodyMedium(colors),
            )
          else
            ...List.generate(items.length, (index) {
              final item = items[index];
              return Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 24.w,
                      child: Text(
                        '${index + 1}.',
                        style: AppTextStyles.bodyMedium(colors),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.registrationNo} -',
                            style: AppTextStyles.body(colors),
                          ),
                          if (item.equipmentName.isNotEmpty)
                            Text(
                              '${item.equipmentName} (${item.year})',
                              style: AppTextStyles.caption(colors),
                            ),
                          if (item.status.isNotEmpty)
                            Text(
                              item.status,
                              style: AppTextStyles.caption(colors).copyWith(
                                color: colors.armyGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
