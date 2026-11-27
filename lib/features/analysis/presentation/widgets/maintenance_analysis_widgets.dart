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
import '../../data/models/maintenance_analysis_models.dart';

class MaintenanceAnalysisFilterBar extends StatelessWidget {
  const MaintenanceAnalysisFilterBar({
    super.key,
    required this.filter,
    required this.onFromDateChanged,
    required this.onToDateChanged,
    required this.onSearch,
    this.onReset,
  });

  final MaintenanceAnalysisQuery filter;
  final ValueChanged<DateTime> onFromDateChanged;
  final ValueChanged<DateTime> onToDateChanged;
  final VoidCallback onSearch;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      child: Column(
        children: [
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

class MaintenanceAnalysisReportContent extends StatelessWidget {
  const MaintenanceAnalysisReportContent({super.key, required this.report});

  final MaintenanceAnalysisReport report;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: StripInspectionChartCard(
                        items: report.stripInspection,
                      ),
                    ),
                    SizedBox(width: AppSpacing.md.w),
                    Expanded(
                      child: QuarterOfLifeChartCard(
                        items: report.quarterOfLife,
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  StripInspectionChartCard(items: report.stripInspection),
                  SizedBox(height: AppSpacing.md.h),
                  QuarterOfLifeChartCard(items: report.quarterOfLife),
                ],
              );
            },
          ),
          SizedBox(height: AppSpacing.md.h),
          BarrelReplacementDueCard(items: report.barrelReplacementDue),
          SizedBox(height: AppSpacing.md.h),
          MaintenanceKpiSection(kpi: report.kpi),
        ],
      ),
    );
  }
}

class StripInspectionChartCard extends StatelessWidget {
  const StripInspectionChartCard({super.key, required this.items});

  final List<StripInspectionItem> items;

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
            'Strip Inspection Due',
            style: AppTextStyles.sectionTitle(colors),
          ),
          SizedBox(height: AppSpacing.lg.h),
          if (items.isEmpty)
            SizedBox(
              height: 160.h,
              child: Center(
                child: Text(
                  'No strip inspection data',
                  style: AppTextStyles.bodyMedium(colors),
                ),
              ),
            )
          else
            SizedBox(
              height: 180.h,
              child: _StripInspectionBarChart(items: items, colors: colors),
            ),
        ],
      ),
    );
  }
}

class _StripInspectionBarChart extends StatelessWidget {
  const _StripInspectionBarChart({
    required this.items,
    required this.colors,
  });

  final List<StripInspectionItem> items;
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
                width: 28.w,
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

class QuarterOfLifeChartCard extends StatelessWidget {
  const QuarterOfLifeChartCard({super.key, required this.items});

  final List<QuarterOfLifeItem> items;

  static const _quarterColors = [
    Color(0xFF2D3921),
    Color(0xFFD4A35D),
    Color(0xFF5C6B4F),
    Color(0xFF8B7355),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final total = items.fold<int>(0, (sum, item) => sum + item.count);
    final hasData = total > 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: AppDecorations.card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quarter of Life',
            style: AppTextStyles.sectionTitle(colors),
          ),
          SizedBox(height: AppSpacing.lg.h),
          if (!hasData)
            SizedBox(
              height: 160.h,
              child: Center(
                child: Text(
                  'No quarter of life data',
                  style: AppTextStyles.bodyMedium(colors),
                ),
              ),
            )
          else
            Row(
              children: [
                SizedBox(
                  width: 130.w,
                  height: 130.w,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 34.r,
                      sections: List.generate(items.length, (index) {
                        final item = items[index];
                        return PieChartSectionData(
                          value: item.count.toDouble(),
                          color: _quarterColors[index % _quarterColors.length],
                          radius: 22.r,
                          showTitle: false,
                        );
                      }),
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.md.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var index = 0; index < items.length; index++)
                        _QuarterLegendRow(
                          color: _quarterColors[index % _quarterColors.length],
                          label: items[index].displayLabel,
                          count: items[index].count,
                        ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _QuarterLegendRow extends StatelessWidget {
  const _QuarterLegendRow({
    required this.color,
    required this.label,
    required this.count,
  });

  final Color color;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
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
              '$label: $count',
              style: AppTextStyles.caption(colors),
            ),
          ),
        ],
      ),
    );
  }
}

class BarrelReplacementDueCard extends StatelessWidget {
  const BarrelReplacementDueCard({super.key, required this.items});

  final List<BarrelReplacementDueItem> items;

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
            'Barrel replacement due',
            style: AppTextStyles.sectionTitle(colors),
          ),
          SizedBox(height: AppSpacing.lg.h),
          if (items.isEmpty)
            Text(
              'No barrel replacement due',
              style: AppTextStyles.bodyMedium(colors),
            )
          else ...[
            Row(
              children: [
                SizedBox(
                  width: 24.w,
                  child: Text('', style: AppTextStyles.caption(colors)),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Regd No',
                    style: AppTextStyles.caption(colors).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Gun',
                    style: AppTextStyles.caption(colors).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'due on',
                    style: AppTextStyles.caption(colors).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.sm.h),
            Divider(color: colors.border, height: 1),
            SizedBox(height: AppSpacing.sm.h),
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
                      flex: 2,
                      child: Text(
                        item.regdNo,
                        style: AppTextStyles.bodyMedium(colors),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        item.gun,
                        style: AppTextStyles.bodyMedium(colors),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        _formatDueDate(item.dueOn),
                        style: AppTextStyles.bodyMedium(colors),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  String _formatDueDate(String dueOn) {
    final date = DateTime.tryParse(dueOn);
    if (date == null) return dueOn;
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

class VehiclesDueForServicingCard extends StatelessWidget {
  const VehiclesDueForServicingCard({super.key, required this.items});

  final List<VehicleDueForServicingItem> items;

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
            'Vehicle due for Servicing',
            style: AppTextStyles.sectionTitle(colors),
          ),
          SizedBox(height: AppSpacing.lg.h),
          if (items.isEmpty)
            Text(
              'No vehicles due for servicing',
              style: AppTextStyles.bodyMedium(colors),
            )
          else ...[
            Row(
              children: [
                SizedBox(
                  width: 24.w,
                  child: Text('', style: AppTextStyles.caption(colors)),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Regd No',
                    style: AppTextStyles.caption(colors).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Vehicle',
                    style: AppTextStyles.caption(colors).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Due on',
                    style: AppTextStyles.caption(colors).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.sm.h),
            Divider(color: colors.border, height: 1),
            SizedBox(height: AppSpacing.sm.h),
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
                      flex: 2,
                      child: Text(
                        item.regdNo,
                        style: AppTextStyles.bodyMedium(colors),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        item.vehicle,
                        style: AppTextStyles.bodyMedium(colors),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        _formatDueDate(item.dueOn),
                        style: AppTextStyles.bodyMedium(colors),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  String _formatDueDate(String dueOn) {
    final date = DateTime.tryParse(dueOn);
    if (date == null) return dueOn;
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

class MaintenanceVehiclesReportContent extends StatelessWidget {
  const MaintenanceVehiclesReportContent({super.key, required this.report});

  final MaintenanceAnalysisReport report;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MaintenanceVehiclesKpiSection(kpi: report.kpi),
          SizedBox(height: AppSpacing.md.h),
          VehiclesDueForServicingCard(items: report.vehiclesDueForServicing),
        ],
      ),
    );
  }
}

class MaintenanceVehiclesKpiSection extends StatelessWidget {
  const MaintenanceVehiclesKpiSection({super.key, required this.kpi});

  final MaintenanceAnalysisKpi kpi;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: AppDecorations.card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Key Performance Indicator',
            style: AppTextStyles.sectionTitle(colors),
          ),
          SizedBox(height: AppSpacing.lg.h),
          _KpiTile(
            label: 'Failure Rate',
            value: '${kpi.failureRate.toStringAsFixed(2)}%',
          ),
          SizedBox(height: AppSpacing.md.h),
          Row(
            children: [
              Expanded(
                child: _KpiTile(
                  label: 'MKBF',
                  value: kpi.mkbf?.toStringAsFixed(2) ?? '—',
                ),
              ),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: _KpiTile(
                  label: 'MTTR (Days)',
                  value: kpi.mttr.toStringAsFixed(1),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md.h),
          _KpiTile(
            label: 'Vehicle due for Servicing',
            value: (kpi.vehiclesDueForServicing ?? 0).toString(),
          ),
          SizedBox(height: AppSpacing.lg.h),
          Text(
            'Failure Rate = Total No of veh/expt fail Reported / '
            '(Total eqpt × Total no. of days)',
            style: AppTextStyles.caption(colors),
          ),
        ],
      ),
    );
  }
}

class MaintenanceAnalysisEmptyPrompt extends StatelessWidget {
  const MaintenanceAnalysisEmptyPrompt({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.xl.w),
      decoration: BoxDecoration(
        color: colors.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        'Tap Search to apply the selected date filter.',
        textAlign: TextAlign.center,
        style: AppTextStyles.bodyMedium(colors),
      ),
    );
  }
}

class MaintenanceAnalysisErrorCard extends StatelessWidget {
  const MaintenanceAnalysisErrorCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Failed to load report',
            style: AppTextStyles.title(colors),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            message,
            style: AppTextStyles.caption(colors),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.lg.h),
          FilledButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class MaintenanceKpiSection extends StatelessWidget {
  const MaintenanceKpiSection({super.key, required this.kpi});

  final MaintenanceAnalysisKpi kpi;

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
            'Key Performance Indicator',
            style: AppTextStyles.sectionTitle(colors),
          ),
          SizedBox(height: AppSpacing.lg.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth = (constraints.maxWidth - AppSpacing.md.w) / 2;
              return Wrap(
                spacing: AppSpacing.md.w,
                runSpacing: AppSpacing.md.h,
                children: [
                  SizedBox(
                    width: tileWidth,
                    child: _KpiTile(
                      label: 'Failure Rate',
                      value: kpi.failureRate.toStringAsFixed(2),
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _KpiTile(
                      label: 'MKBF',
                      value: kpi.mkbf?.toStringAsFixed(1) ?? '—',
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _KpiTile(
                      label: 'MTTR (days)',
                      value: kpi.mttr.toStringAsFixed(1),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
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
