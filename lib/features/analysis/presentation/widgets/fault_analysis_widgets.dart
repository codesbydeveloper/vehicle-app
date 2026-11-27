import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/helpers/app_decorations.dart';
import '../../data/models/fault_analysis_models.dart';

class FaultAnalysisReportContent extends StatelessWidget {
  const FaultAnalysisReportContent({super.key, required this.report});

  final FaultAnalysisReport report;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EquipmentSummaryChartCard(
            equipmentHeld: report.equipmentHeld,
            equipmentFailure: report.equipmentFailure,
            equipmentHeldLabel: report.equipmentHeldLabel,
            equipmentFailureLabel: report.equipmentFailureLabel,
          ),
          SizedBox(height: AppSpacing.md.h),
          SystemFailureChartCard(items: report.systemFailures),
          SizedBox(height: AppSpacing.md.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 700;
              if (isWide) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 3,
                        child: SparePartsUtilizationChartCard(
                          items: report.sparePartsUtilization,
                        ),
                      ),
                      // SizedBox(width: AppSpacing.md.w),
                      // Expanded(
                      //   flex: 2,
                      //   child: FaultAnalysisKpiSection(kpi: report.resolvedKpi),
                      // ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  SparePartsUtilizationChartCard(
                    items: report.sparePartsUtilization,
                  ),
                  // SizedBox(height: AppSpacing.md.h),
                  // FaultAnalysisKpiSection(kpi: report.resolvedKpi),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class EquipmentSummaryChartCard extends StatelessWidget {
  const EquipmentSummaryChartCard({
    super.key,
    required this.equipmentHeld,
    required this.equipmentFailure,
    this.equipmentHeldLabel,
    this.equipmentFailureLabel,
  });

  final int equipmentHeld;
  final int equipmentFailure;
  final String? equipmentHeldLabel;
  final String? equipmentFailureLabel;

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
          Row(
            children: [
              _LegendDot(color: colors.armyGreen),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: Text(
                  equipmentHeldLabel ?? 'Total No of Veh/Eqpt Held',
                  style: AppTextStyles.caption(colors),
                ),
              ),
              SizedBox(width: AppSpacing.md.w),
              _LegendDot(color: colors.nmcRed),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: Text(
                  equipmentFailureLabel ?? 'Total No of Veh failure',
                  style: AppTextStyles.caption(colors),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg.h),
          SizedBox(
            height: 180.h,
            child: _EquipmentSummaryBarChart(
              equipmentHeld: equipmentHeld,
              equipmentFailure: equipmentFailure,
              colors: colors,
            ),
          ),
        ],
      ),
    );
  }
}

class _EquipmentSummaryBarChart extends StatelessWidget {
  const _EquipmentSummaryBarChart({
    required this.equipmentHeld,
    required this.equipmentFailure,
    required this.colors,
  });

  final int equipmentHeld;
  final int equipmentFailure;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final maxCount = [equipmentHeld, equipmentFailure].fold(
      0,
      (max, value) => value > max ? value : max,
    );
    final maxY = maxCount == 0 ? 4.0 : maxCount.toDouble() + 4;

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
                rod.toY.toInt().toString(),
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
              reservedSize: 32,
              getTitlesWidget: (value, meta) {
                final labels = ['Held', 'Failure'];
                final index = value.toInt();
                if (index < 0 || index >= labels.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Text(
                    labels[index],
                    style: AppTextStyles.caption(colors),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          BarChartGroupData(
            x: 0,
            barRods: [
              BarChartRodData(
                toY: equipmentHeld.toDouble(),
                color: colors.armyGreen,
                width: 48.w,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
            showingTooltipIndicators: const [0],
          ),
          BarChartGroupData(
            x: 1,
            barRods: [
              BarChartRodData(
                toY: equipmentFailure.toDouble(),
                color: colors.nmcRed,
                width: 48.w,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
            showingTooltipIndicators: const [0],
          ),
        ],
      ),
    );
  }
}

class SystemFailureChartCard extends StatelessWidget {
  const SystemFailureChartCard({super.key, required this.items});

  final List<FaultAnalysisCountItem> items;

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
          Text(
            'System v/s Total No of system failure',
            style: AppTextStyles.sectionTitle(colors),
          ),
          SizedBox(height: AppSpacing.lg.h),
          if (items.isEmpty)
            SizedBox(
              height: 160.h,
              child: Center(
                child: Text(
                  'No system failure data',
                  style: AppTextStyles.bodyMedium(colors),
                ),
              ),
            )
          else
            _HorizontalBarChartList(
              items: items,
              colors: colors,
              barColor: colors.armyGreen,
            ),
        ],
      ),
    );
  }
}

class SparePartsUtilizationChartCard extends StatelessWidget {
  const SparePartsUtilizationChartCard({super.key, required this.items});

  final List<FaultAnalysisCountItem> items;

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
                  'No spare parts utilization data',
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

// class FaultAnalysisKpiSection extends StatelessWidget {
//   const FaultAnalysisKpiSection({super.key, required this.kpi});

//   final FaultAnalysisKpi kpi;

//   @override
//   Widget build(BuildContext context) {
//     final colors = context.appColors;

//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(AppSpacing.lg.w),
//       decoration: AppDecorations.card(colors),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           Text(
//             'Maintenance Analysis',
//             style: AppTextStyles.sectionTitle(colors),
//           ),
//           SizedBox(height: AppSpacing.lg.h),
//           _KpiTile(
//             label: 'Fail-off rate',
//             value: kpi.failOffRate != null
//                 ? '${kpi.failOffRate!.toStringAsFixed(2)}%'
//                 : '—',
//           ),
//           SizedBox(height: AppSpacing.md.h),
//           _KpiTile(
//             label: 'MTBF',
//             value: kpi.mtbf?.toStringAsFixed(0) ?? '—',
//           ),
//           SizedBox(height: AppSpacing.md.h),
//           _KpiTile(
//             label: 'MTTR',
//             value: kpi.mttr != null ? '${kpi.mttr!.toStringAsFixed(0)} HRS' : '—',
//           ),
//           SizedBox(height: AppSpacing.lg.h),
//           Text(
//             'Fail-off rate = Total No of veh/Eqpt failure / '
//             '(Total eqpt × Total no. of days)',
//             style: AppTextStyles.caption(colors),
//           ),
//         ],
//       ),
//     );
//   }
// }

class _HorizontalBarChartList extends StatelessWidget {
  const _HorizontalBarChartList({
    required this.items,
    required this.colors,
    required this.barColor,
  });

  final List<FaultAnalysisCountItem> items;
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
            return _HorizontalBarRow(
              label: items[index].name,
              count: items[index].count,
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

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md.w,
        vertical: AppSpacing.lg.h,
      ),
      decoration: BoxDecoration(
        color: colors.white,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption(colors)),
          SizedBox(height: AppSpacing.sm.h),
          Text(value, style: AppTextStyles.title(colors)),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10.w,
      height: 10.w,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

