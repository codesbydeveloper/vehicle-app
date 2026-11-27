import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../features/shared/models/dashboard_summary.dart';
import '../../config/app_colors.dart';
import '../../config/app_radius.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../helpers/app_decorations.dart';

class ServicingDueCard extends StatefulWidget {
  const ServicingDueCard({super.key, required this.summary});

  final ServicingDueSummary summary;

  @override
  State<ServicingDueCard> createState() => _ServicingDueCardState();
}

class _ServicingDueCardState extends State<ServicingDueCard> {
  bool _showAllDueItems = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hiddenDueCount = widget.summary.items.length > 4
        ? widget.summary.items.length - 4
        : 0;
    final dueItems = _showAllDueItems || hiddenDueCount == 0
        ? widget.summary.items
        : widget.summary.items.take(4).toList();

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: AppDecorations.card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.summary.title,
                  style: AppTextStyles.sectionTitle(colors),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: colors.primaryGold.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  '${widget.summary.total.toString().padLeft(2, '0')} Due',
                  style: AppTextStyles.bodyMedium(colors).copyWith(
                    color: colors.armyGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md.h),
          Wrap(
            spacing: AppSpacing.sm.w,
            runSpacing: AppSpacing.sm.h,
            children: widget.summary.breakdown
                .map((item) => _ServicingDueCategoryChip(item: item))
                .toList(),
          ),
          if (dueItems.isNotEmpty) ...[
            SizedBox(height: AppSpacing.lg.h),
            ...dueItems.map((item) => _ServicingDueItemRow(item: item)),
            if (hiddenDueCount > 0)
              _ShowMoreDueButton(
                hiddenDueCount: hiddenDueCount,
                isExpanded: _showAllDueItems,
                onTap: () {
                  setState(() {
                    _showAllDueItems = !_showAllDueItems;
                  });
                },
              ),
          ],
        ],
      ),
    );
  }
}

class _ShowMoreDueButton extends StatelessWidget {
  const _ShowMoreDueButton({
    required this.hiddenDueCount,
    required this.isExpanded,
    required this.onTap,
  });

  final int hiddenDueCount;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: colors.armyGreen,
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          minimumSize: Size.zero,
        ),
        icon: Icon(
          isExpanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
          size: 16.sp,
        ),
        label: Text(
          isExpanded ? 'Show fewer due' : '+ $hiddenDueCount more due',
          style: AppTextStyles.caption(colors).copyWith(
            color: colors.armyGreen,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ServicingDueCategoryChip extends StatelessWidget {
  const _ServicingDueCategoryChip({required this.item});

  final ServicingDueCategoryCount item;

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
    final hasDue = item.count > 0;

    return Container(
      width: 96.w,
      padding: EdgeInsets.all(AppSpacing.sm.w),
      decoration: BoxDecoration(
        color: hasDue ? colors.summaryCream : colors.grey50,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: hasDue ? colors.primaryGold : colors.border,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _iconFor(item.categoryId),
            size: 18.sp,
            color: hasDue ? colors.armyGreen : colors.grey500,
          ),
          SizedBox(height: 4.h),
          Text(
            item.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption(colors),
          ),
          SizedBox(height: 2.h),
          Text(
            item.count.toString().padLeft(2, '0'),
            style: AppTextStyles.bodyMedium(colors).copyWith(
              fontWeight: FontWeight.w700,
              color: hasDue ? colors.armyGreen : colors.grey500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ServicingDueItemRow extends StatelessWidget {
  const _ServicingDueItemRow({required this.item});

  final ServicingDueItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.md.w),
        decoration: BoxDecoration(
          color: colors.white,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LucideIcons.calendar, size: 18.sp, color: colors.warning),
            SizedBox(width: AppSpacing.sm.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.name} • ${item.regdNo}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium(colors).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    _subtitle(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(colors),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.sm.w),
            Text(
              item.categoryLabel,
              style: AppTextStyles.caption(colors).copyWith(
                color: colors.grey600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle() {
    final parts = <String>[
      if (item.nextServiceDueDate != null && item.nextServiceDueDate!.isNotEmpty)
        'Due: ${item.nextServiceDueDate}',
      if (item.dueReasonLabel != null && item.dueReasonLabel!.isNotEmpty)
        item.dueReasonLabel!,
    ];
    return parts.join(' • ');
  }
}
