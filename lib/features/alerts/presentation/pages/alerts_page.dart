import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/widgets/app_bar/custom_app_bar.dart';
import '../../../shared/models/alert_item.dart';
import '../../../shared/providers/app_providers.dart';
import '../widgets/alert_filter_chips.dart';
import '../widgets/alert_tile.dart';
import '../widgets/alerts_summary_banner.dart';

class AlertsPage extends ConsumerWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final alerts = ref.watch(alertsProvider);
    final filtered = ref.watch(filteredAlertsProvider);
    final unread = alerts.where((a) => !a.isRead).length;
    final critical = alerts
        .where((a) => a.priority == AlertPriority.high || a.type == AlertType.critical)
        .length;

    return ColoredBox(
      color: colors.background,
      child: Column(
        children: [
          CustomHeaderImage(
            child: CustomAppBar(
              title: 'Alerts',
              showMenu: true,
              onMenu: () =>
                  ref.read(mainScaffoldKeyProvider).currentState?.openDrawer(),
            ),
          ),
          Expanded(
            child: Transform.translate(
              offset: Offset(0, -20.h),
              child: Container(
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
                ),
                child: filtered.isEmpty
                    ? _EmptyAlerts(filter: ref.watch(alertFilterProvider))
                    : SingleChildScrollView(
                        padding: EdgeInsets.only(top: AppSpacing.lg.h, bottom: AppSpacing.huge.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AlertsSummaryBanner(
                              total: alerts.length,
                              unread: unread,
                              critical: critical,
                            ).animate().fadeIn(),
                            SizedBox(height: AppSpacing.lg.h),
                            const AlertFilterChips(),
                            SizedBox(height: AppSpacing.md.h),
                            ...filtered.map((alert) => AlertTile(alert: alert).animate().fadeIn()),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyAlerts extends StatelessWidget {
  const _EmptyAlerts({required this.filter});

  final String filter;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_off_outlined, size: 48.sp, color: colors.grey400),
            SizedBox(height: AppSpacing.md.h),
            Text('No alerts found', style: AppTextStyles.title(colors)),
            SizedBox(height: AppSpacing.sm.h),
            Text(
              filter == 'All'
                  ? 'You are all caught up.'
                  : 'No $filter alerts at the moment.',
              style: AppTextStyles.caption(colors),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
