import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/helpers/app_decorations.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/textfields/app_text_field.dart';
import '../../data/models/equipment_search_models.dart';
import '../../data/repositories/equipment_search_repository.dart';
import '../models/log_category.dart';
import '../utils/equipment_search_helpers.dart';

class EquipmentSearchSection extends ConsumerStatefulWidget {
  const EquipmentSearchSection({
    super.key,
    required this.category,
    required this.regdNoController,
    this.onEquipmentFound,
    this.onVisitSelected,
    this.showAddVisitButton = false,
    this.enabled = true,
    this.autoSearchRegdNo,
  });

  final LogCategory category;
  final TextEditingController regdNoController;
  final ValueChanged<EquipmentSearchResult>? onEquipmentFound;
  final ValueChanged<EquipmentVisit>? onVisitSelected;
  final bool showAddVisitButton;
  final bool enabled;
  final String? autoSearchRegdNo;

  @override
  ConsumerState<EquipmentSearchSection> createState() =>
      _EquipmentSearchSectionState();
}

class _EquipmentSearchSectionState extends ConsumerState<EquipmentSearchSection> {
  EquipmentSearchResult? _result;
  bool _isSearching = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final regdNo = widget.autoSearchRegdNo;
    if (regdNo != null && regdNo.isNotEmpty) {
      widget.regdNoController.text = regdNo;
      WidgetsBinding.instance.addPostFrameCallback((_) => _search(regdNo));
    }
  }

  Future<void> _search([String? regdNo]) async {
    final query = (regdNo ?? widget.regdNoController.text).trim();
    if (query.isEmpty) {
      setState(() => _error = 'Please enter ${widget.category.equipmentRegdLabel}');
      return;
    }

    setState(() {
      _isSearching = true;
      _error = null;
    });

    try {
      final result = await ref.read(equipmentSearchRepositoryProvider).search(
            category: widget.category.equipmentSearchCategory,
            regdNo: query,
          );
      if (!mounted) return;

      setState(() {
        _result = result;
        _isSearching = false;
      });

      if (result.found && result.equipment != null) {
        widget.onEquipmentFound?.call(result);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SectionCardShell(
      title: 'Search Equipment',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppTextField(
                  controller: widget.regdNoController,
                  label: widget.category.equipmentRegdLabel,
                  hint: 'Enter ${widget.category.equipmentRegdLabel}',
                  readOnly: !widget.enabled,
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              SizedBox(
                width: 96.w,
                child: PrimaryButton(
                  label: _isSearching ? '...' : 'Search',
                  onPressed: !widget.enabled || _isSearching ? null : () => _search(),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            SizedBox(height: AppSpacing.sm.h),
            Text(
              _error!,
              style: AppTextStyles.caption(colors).copyWith(color: colors.error),
            ),
          ],
          if (_result != null) ...[
            SizedBox(height: AppSpacing.md.h),
            EquipmentSearchResultBanner(result: _result!),
            if (_result!.found && _result!.visits.isNotEmpty) ...[
              SizedBox(height: AppSpacing.md.h),
              EquipmentVisitHistoryList(
                visits: _result!.visits,
                onVisitTap: widget.onVisitSelected,
              ),
            ],
            if (widget.showAddVisitButton && _result!.found) ...[
              SizedBox(height: AppSpacing.md.h),
              PrimaryButton(
                label: 'Add New Visit',
                onPressed: () {
                  final regdNo = Uri.encodeComponent(
                    widget.regdNoController.text.trim(),
                  );
                  context.push('${widget.category.addRoute}?regdNo=$regdNo');
                },
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class EquipmentSearchPanel extends ConsumerStatefulWidget {
  const EquipmentSearchPanel({
    super.key,
    required this.category,
    this.onVisitSelected,
    this.showAddVisitButton = false,
  });

  final LogCategory category;
  final ValueChanged<EquipmentVisit>? onVisitSelected;
  final bool showAddVisitButton;

  @override
  ConsumerState<EquipmentSearchPanel> createState() =>
      _EquipmentSearchPanelState();
}

class _EquipmentSearchPanelState extends ConsumerState<EquipmentSearchPanel> {
  final _searchController = TextEditingController();
  EquipmentSearchResult? _result;
  bool _isSearching = false;
  String? _error;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() => _error = 'Please enter ${widget.category.equipmentRegdLabel}');
      return;
    }

    setState(() {
      _isSearching = true;
      _error = null;
    });

    try {
      final result = await ref.read(equipmentSearchRepositoryProvider).search(
            category: widget.category.equipmentSearchCategory,
            regdNo: query,
          );
      if (!mounted) return;
      setState(() {
        _result = result;
        _isSearching = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      margin: EdgeInsets.fromLTRB(
        AppSpacing.lg.w,
        AppSpacing.lg.h,
        AppSpacing.lg.w,
        0,
      ),
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: AppDecorations.card(colors),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Search by ${widget.category.equipmentRegdLabel}',
            style: AppTextStyles.sectionTitle(colors),
          ),
          SizedBox(height: AppSpacing.md.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppTextField(
                  controller: _searchController,
                  label: widget.category.equipmentRegdLabel,
                  hint: 'Enter ${widget.category.equipmentRegdLabel}',
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              SizedBox(
                width: 96.w,
                child: PrimaryButton(
                  label: _isSearching ? '...' : 'Search',
                  onPressed: _isSearching ? null : _search,
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            SizedBox(height: AppSpacing.sm.h),
            Text(
              _error!,
              style: AppTextStyles.caption(colors).copyWith(color: colors.error),
            ),
          ],
          if (_result != null) ...[
            SizedBox(height: AppSpacing.md.h),
            EquipmentSearchResultBanner(result: _result!),
            if (widget.showAddVisitButton && _result!.found) ...[
              SizedBox(height: AppSpacing.md.h),
              PrimaryButton(
                label: 'Add New Visit',
                onPressed: () {
                  final regdNo = Uri.encodeComponent(_searchController.text.trim());
                  context.push('${widget.category.addRoute}?regdNo=$regdNo');
                },
              ),
            ],
            if (_result!.visits.isNotEmpty) ...[
              SizedBox(height: AppSpacing.md.h),
              EquipmentVisitHistoryList(
                visits: _result!.visits,
                onVisitTap: widget.onVisitSelected ??
                    (visit) => context.push(widget.category.detailRoute(visit.logId)),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class EquipmentSearchResultBanner extends StatelessWidget {
  const EquipmentSearchResultBanner({super.key, required this.result});

  final EquipmentSearchResult result;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final equipment = result.equipment;

    if (!result.found || equipment == null) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.md.w),
        decoration: BoxDecoration(
          color: colors.summaryCream,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: colors.border),
        ),
        child: Text(
          result.message ?? 'Equipment not found. Enter details for a new record.',
          style: AppTextStyles.bodyMedium(colors),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.md.w),
      decoration: BoxDecoration(
        color: colors.summaryCream,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            equipment.equipmentName,
            style: AppTextStyles.bodyMedium(colors).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppSpacing.xs.h),
          Text(
            '${result.regdNo} • Previous visits: ${result.visitCount}',
            style: AppTextStyles.caption(colors),
          ),
          if (equipment.makeAndType != null && equipment.makeAndType!.isNotEmpty)
            Text(
              equipment.makeAndType!,
              style: AppTextStyles.caption(colors),
            ),
        ],
      ),
    );
  }
}

class EquipmentVisitHistoryList extends StatefulWidget {
  const EquipmentVisitHistoryList({
    super.key,
    required this.visits,
    this.onVisitTap,
  });

  final List<EquipmentVisit> visits;
  final ValueChanged<EquipmentVisit>? onVisitTap;

  @override
  State<EquipmentVisitHistoryList> createState() =>
      _EquipmentVisitHistoryListState();
}

class _EquipmentVisitHistoryListState extends State<EquipmentVisitHistoryList> {
  var _showAllVisits = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hiddenVisitCount = widget.visits.length > 2 ? widget.visits.length - 2 : 0;
    final visibleVisits = _showAllVisits || hiddenVisitCount == 0
        ? widget.visits
        : widget.visits.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Previous Visits', style: AppTextStyles.caption(colors)),
        SizedBox(height: AppSpacing.sm.h),
        ...List.generate(visibleVisits.length, (index) {
          final visit = visibleVisits[index];
          return Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
            child: Material(
              color: colors.white,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: widget.onVisitTap == null
                    ? null
                    : () => widget.onVisitTap!(visit),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(AppSpacing.md.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Visit ${visit.visitNo}',
                        style: AppTextStyles.bodyMedium(colors).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        formatEquipmentVisitSummary(visit),
                        style: AppTextStyles.caption(colors),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        if (hiddenVisitCount > 0)
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: () =>
                  setState(() => _showAllVisits = !_showAllVisits),
              icon: Icon(
                _showAllVisits
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
              ),
              label: Text(
                _showAllVisits
                    ? 'Show fewer visits'
                    : 'Show $hiddenVisitCount more visits',
              ),
            ),
          ),
      ],
    );
  }
}

class SectionCardShell extends StatelessWidget {
  const SectionCardShell({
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
      margin: EdgeInsets.only(bottom: AppSpacing.md.h),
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
