import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../config/app_colors.dart';
import '../../config/app_radius.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import 'app_text_field.dart';

InputDecoration _fieldDecoration() {
  return InputDecoration(
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
  );
}

class DropdownField extends StatefulWidget {
  const DropdownField({
    super.key,
    required this.items,
    this.value,
    this.hint,
    this.label,
    this.isRequired = false,
    this.onChanged,
    this.enabled = true,
  });

  final List<String> items;
  final String? value;
  final String? hint;
  final String? label;
  final bool isRequired;
  final ValueChanged<String?>? onChanged;
  final bool enabled;

  @override
  State<DropdownField> createState() => _DropdownFieldState();
}

class _DropdownFieldState extends State<DropdownField> {
  String? _selectedValue;

  @override
  void initState() {
    super.initState();
    _syncSelectedValue();
  }

  @override
  void didUpdateWidget(DropdownField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value || widget.items != oldWidget.items) {
      _syncSelectedValue();
    }
  }

  void _syncSelectedValue() {
    if (widget.value != null && widget.items.contains(widget.value)) {
      _selectedValue = widget.value;
      return;
    }
    if (_selectedValue != null && !widget.items.contains(_selectedValue)) {
      _selectedValue = null;
    }
  }

  String? get _effectiveValue {
    if (_selectedValue != null && widget.items.contains(_selectedValue)) {
      return _selectedValue;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          AppLabel(label: widget.label!, isRequired: widget.isRequired),
        SizedBox(
          child: InputDecorator(
            decoration: _fieldDecoration().copyWith(
              contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _effectiveValue,
                isExpanded: true,
                isDense: true,
                padding: EdgeInsets.zero,
                style: AppTextStyles.body(colors).copyWith(height: 1.2),
                hint: Text(
                  widget.hint ?? 'Select',
                  style: AppTextStyles.body(colors).copyWith(color: colors.grey500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                icon: Icon(LucideIcons.chevronDown, size: 20.sp, color: colors.grey500),
                menuMaxHeight: 280.h,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                dropdownColor: colors.cardColor,
                items: widget.items
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(
                          e,
                          style: AppTextStyles.body(colors),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: widget.enabled
                    ? (value) {
                        setState(() => _selectedValue = value);
                        widget.onChanged?.call(value);
                      }
                    : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    this.value,
    this.hint = 'DD-MM-YYYY',
    this.label,
    this.isRequired = false,
    this.onDateSelected,
    this.enabled = true,
  });

  final DateTime? value;
  final String hint;
  final String? label;
  final bool isRequired;
  final ValueChanged<DateTime>? onDateSelected;
  final bool enabled;

  Future<void> _pickDate(BuildContext context) async {
    if (!enabled) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) onDateSelected?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final display = value != null
        ? '${value!.day.toString().padLeft(2, '0')}-${value!.month.toString().padLeft(2, '0')}-${value!.year}'
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) AppLabel(label: label!, isRequired: isRequired),
        SizedBox(
          child: InkWell(
            onTap: enabled ? () => _pickDate(context) : null,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: InputDecorator(
              decoration: _fieldDecoration(),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      display ?? hint,
                      style: AppTextStyles.body(colors).copyWith(
                        color: display == null ? colors.grey500 : colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(LucideIcons.calendar, size: 20.sp, color: colors.grey500),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class UploadField extends StatelessWidget {
  const UploadField({
    super.key,
    this.label,
    this.hint = 'Upload photos of vehicle or documents',
    this.onTap,
    this.selectedText,
  });

  final String? label;
  final String hint;
  final VoidCallback? onTap;
  final String? selectedText;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) AppLabel(label: label!),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: InputDecorator(
            decoration: const InputDecoration(),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedText ?? hint,
                    style: AppTextStyles.body(colors).copyWith(
                      color: selectedText == null ? colors.grey500 : colors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: AppSpacing.sm.w),
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.border, style: BorderStyle.solid),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(LucideIcons.cloudUpload, size: 20.sp, color: colors.grey500),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
