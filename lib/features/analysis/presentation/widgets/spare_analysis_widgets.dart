import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/helpers/app_decorations.dart';
import '../../data/models/mission_reliability_models.dart';
import '../../data/models/spare_analysis_models.dart';

class SpareAnalysisReportContent extends StatelessWidget {
  const SpareAnalysisReportContent({super.key, required this.report});

  final SpareAnalysisReport report;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      child: SpareConsumptionChartCard(
        items: report.spareConsumption,
        colors: colors,
      ),
    );
  }
}

class SpareConsumptionChartCard extends StatelessWidget {
  const SpareConsumptionChartCard({
    super.key,
    required this.items,
    required this.colors,
  });

  final List<SpareConsumptionItem> items;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: AppDecorations.card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Spare part's Utilisation",
            style: AppTextStyles.sectionTitle(colors),
          ),
          SizedBox(height: AppSpacing.lg.h),
          if (items.isEmpty)
            SizedBox(
              height: 160.h,
              child: Center(
                child: Text(
                  'No spare consumption data',
                  style: AppTextStyles.bodyMedium(colors),
                ),
              ),
            )
          else
            _HorizontalBarChartList(
              items: items,
              colors: colors,
              barColor: colors.primaryGold,
            ),
        ],
      ),
    );
  }
}

class _HorizontalBarChartList extends StatelessWidget {
  const _HorizontalBarChartList({
    required this.items,
    required this.colors,
    required this.barColor,
  });

  final List<SpareConsumptionItem> items;
  final AppColors colors;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final maxCount = items.map((e) => e.count).fold(0, (a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, __) => SizedBox(height: AppSpacing.md.h),
          itemBuilder: (context, index) {
            final item = items[index];
            return _HorizontalBarRow(
              label: item.name,
              count: item.count,
              maxCount: maxCount,
              colors: colors,
              barColor: barColor,
            );
          },
        ),
        SizedBox(height: AppSpacing.md.h),
        _HorizontalBarAxis(
          maxCount: maxCount,
          colors: colors,
          labelWidth: 110.w,
        ),
      ],
    );
  }
}

class _HorizontalBarRow extends StatelessWidget {
  const _HorizontalBarRow({
    required this.label,
    required this.count,
    required this.maxCount,
    required this.colors,
    required this.barColor,
  });

  final String label;
  final int count;
  final int maxCount;
  final AppColors colors;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final fraction = maxCount == 0 ? 0.0 : count / maxCount;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 110.w,
          child: Text(
            label,
            style: AppTextStyles.bodyMedium(colors),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(width: AppSpacing.sm.w),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final spacing = AppSpacing.sm.w;
              final countLabelWidth = 28.w;
              final maxBarWidth = (constraints.maxWidth - countLabelWidth - spacing)
                  .clamp(0.0, double.infinity);
              final barWidth = maxBarWidth * fraction;

              return SizedBox(
                height: 22.h,
                child: Row(
                  children: [
                    if (count > 0)
                      Container(
                        width: barWidth,
                        height: 22.h,
                        color: barColor,
                      ),
                    SizedBox(width: spacing),
                    SizedBox(
                      width: countLabelWidth,
                      child: Text(
                        '$count',
                        style: AppTextStyles.bodyMedium(colors).copyWith(
                          color: barColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HorizontalBarAxis extends StatelessWidget {
  const _HorizontalBarAxis({
    required this.maxCount,
    required this.colors,
    required this.labelWidth,
  });

  final int maxCount;
  final AppColors colors;
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: labelWidth),
        SizedBox(width: AppSpacing.sm.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(height: 1, color: colors.grey300),
              SizedBox(height: AppSpacing.xs.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('0', style: AppTextStyles.caption(colors)),
                  Text('$maxCount', style: AppTextStyles.caption(colors)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
