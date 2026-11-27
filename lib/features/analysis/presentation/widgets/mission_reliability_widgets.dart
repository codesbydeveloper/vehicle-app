import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/helpers/app_decorations.dart';
import '../../data/models/mission_reliability_models.dart';

class MissionReliabilityChartCard extends StatelessWidget {
  const MissionReliabilityChartCard({super.key, required this.report});

  final MissionReliabilityReport report;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasData = report.total > 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: AppDecorations.card(colors),
      child: hasData
          ? Row(
              children: [
                SizedBox(
                  width: 130.w,
                  height: 130.w,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 34.r,
                      sections: [
                        _section(
                          value: report.fmc.count.toDouble(),
                          color: colors.fmcGreen,
                        ),
                        _section(
                          value: report.pmc.count.toDouble(),
                          color: colors.pmcOrange,
                        ),
                        _section(
                          value: report.nmc.count.toDouble(),
                          color: colors.nmcRed,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.lg.w),
                Expanded(child: _buildLegend(colors)),
              ],
            )
          : SizedBox(
              height: 130.h,
              child: Center(
                child: Text(
                  'No mission reliability data',
                  style: AppTextStyles.bodyMedium(colors),
                ),
              ),
            ),
    );
  }

  Widget _buildLegend(AppColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${report.total.toString().padLeft(2, '0')} Total',
          style: AppTextStyles.title(colors),
        ),
        SizedBox(height: AppSpacing.md.h),
        _LegendRow(
          color: colors.fmcGreen,
          label:
                      'FMC ${report.fmc.count} (${report.fmc.percentage.toStringAsFixed(2)}%)',
        ),
        _LegendRow(
          color: colors.pmcOrange,
          label:
                      'PMC ${report.pmc.count} (${report.pmc.percentage.toStringAsFixed(2)}%)',
        ),
        _LegendRow(
          color: colors.nmcRed,
          label:
                      'NMC ${report.nmc.count} (${report.nmc.percentage.toStringAsFixed(2)}%)',
        ),
      ],
    );
  }

  PieChartSectionData _section({
    required double value,
    required Color color,
  }) {
    return PieChartSectionData(
      value: value,
      color: color,
      radius: 22.r,
      showTitle: false,
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
      child: Row(
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: AppSpacing.sm.w),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.caption(context.appColors),
            ),
          ),
        ],
      ),
    );
  }
}

class SpareConsumptionCard extends StatelessWidget {
  const SpareConsumptionCard({
    super.key,
    required this.items,
    required this.category,
    required this.subCategory,
    required this.fromDate,
    required this.toDate,
  });

  final List<SpareConsumptionItem> items;
  final String category;
  final String? subCategory;
  final String? fromDate;
  final String? toDate;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: AppDecorations.card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spare Consumption Analysis',
            style: AppTextStyles.sectionTitle(colors),
          ),
          SizedBox(height: AppSpacing.md.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md.w,
              vertical: AppSpacing.sm.h,
            ),
            decoration: BoxDecoration(
              color: colors.grey100,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text('Category', style: AppTextStyles.caption(colors)),
                ),
                Expanded(
                  flex: 2,
                  child: Text('Sub Category', style: AppTextStyles.caption(colors)),
                ),
                Expanded(
                  child: Text('Date From', style: AppTextStyles.caption(colors)),
                ),
                Expanded(
                  child: Text('To', style: AppTextStyles.caption(colors)),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.sm.h),
          if (items.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg.h),
              child: Center(
                child: Text(
                  'No spare consumption data found',
                  style: AppTextStyles.bodyMedium(colors),
                ),
              ),
            )
          else
            ...List.generate(items.length, (index) {
              final item = items[index];
              return Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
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
                      child: Text(
                        '${item.name} - ${item.count.toString().padLeft(2, '0')}',
                        style: AppTextStyles.body(colors),
                      ),
                    ),
                  ],
                ),
              );
            }),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            [
              category,
              subCategory ?? 'All',
              fromDate ?? '-',
              toDate ?? '-',
            ].join(' | '),
            style: AppTextStyles.caption(colors),
          ),
        ],
      ),
    );
  }
}
