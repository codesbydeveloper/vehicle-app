import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../helpers/app_decorations.dart';
import '../../../features/shared/models/dashboard_summary.dart';
import '../../../features/shared/models/mission_status.dart';

class ChartCard extends StatelessWidget {
  const ChartCard({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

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
          Text(title, style: AppTextStyles.sectionTitle(colors)),
          SizedBox(height: AppSpacing.lg.h),
          child,
        ],
      ),
    );
  }
}

class AssetHoldingChart extends StatelessWidget {
  const AssetHoldingChart({super.key, required this.items});

  final List<AssetHoldingItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final maxY = items.map((e) => e.count).reduce((a, b) => a > b ? a : b).toDouble();

    return SizedBox(
      height: 190.h,
      child: BarChart(
        BarChartData(
          maxY: maxY + 4,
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
                  rod.toY.toStringAsFixed(1),
                  AppTextStyles.caption(colors).copyWith(
                    color: colors.success,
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
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= items.length) return const SizedBox.shrink();
                  return Padding(
                    padding: EdgeInsets.only(top: 8.h),
                    child: Text(
                      items[index].label,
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
                  color: colors.success,
                  width: 24.w,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
              showingTooltipIndicators: [0],
            );
          }),
        ),
      ),
    );
  }
}

class MissionReliabilityWidget extends StatelessWidget {
  const MissionReliabilityWidget({super.key, required this.status});

  final MissionStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: [
        SizedBox(
          width: 120.w,
          height: 120.w,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 36.r,
              sections: [
                PieChartSectionData(
                  value: status.fmc.toDouble(),
                  color: colors.fmcGreen,
                  radius: 20.r,
                  showTitle: false,
                ),
                PieChartSectionData(
                  value: status.pmc.toDouble(),
                  color: colors.pmcOrange,
                  radius: 20.r,
                  showTitle: false,
                ),
                PieChartSectionData(
                  value: status.nmc.toDouble(),
                  color: colors.nmcRed,
                  radius: 20.r,
                  showTitle: false,
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: AppSpacing.lg.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${status.total.toString().padLeft(2, '0')} Total',
                style: AppTextStyles.title(colors),
              ),
              SizedBox(height: AppSpacing.md.h),
              _LegendItem(color: colors.fmcGreen, label: 'FMC ${status.fmc} (${status.fmcPercent.toStringAsFixed(0)}%)'),
              _LegendItem(color: colors.pmcOrange, label: 'PMC ${status.pmc} (${status.pmcPercent.toStringAsFixed(0)}%)'),
              _LegendItem(color: colors.nmcRed, label: 'NMC ${status.nmc} (${status.nmcPercent.toStringAsFixed(0)}%)'),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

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
          Text(label, style: AppTextStyles.caption(context.appColors)),
        ],
      ),
    );
  }
}
