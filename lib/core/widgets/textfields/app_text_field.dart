import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';

class AppLabel extends StatelessWidget {
  const AppLabel({
    super.key,
    required this.label,
    this.isRequired = false,
  });

  final String label;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
      child: RichText(
        text: TextSpan(
          text: label,
          style: AppTextStyles.label(colors),
          children: [
            if (isRequired)
              TextSpan(
                text: ' *',
                style: AppTextStyles.label(colors).copyWith(color: colors.error),
              ),
          ],
        ),
      ),
    );
  }
}

class RequiredLabel extends AppLabel {
  const RequiredLabel({super.key, required super.label}) : super(isRequired: true);
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.hint,
    this.label,
    this.isRequired = false,
    this.suffix,
    this.prefix,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
    this.readOnly = false,
    this.onTap,
  });

  final TextEditingController? controller;
  final String? hint;
  final String? label;
  final bool isRequired;
  final Widget? suffix;
  final Widget? prefix;
  final TextInputType? keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) AppLabel(label: label!, isRequired: isRequired),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          readOnly: readOnly,
          onTap: onTap,
          onChanged: onChanged,
          style: AppTextStyles.body(colors),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefix,
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.controller,
    this.hint,
    this.label,
    this.isRequired = false,
    this.prefix,
  });

  final TextEditingController? controller;
  final String? hint;
  final String? label;
  final bool isRequired;
  final Widget? prefix;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          AppLabel(label: widget.label!, isRequired: widget.isRequired),
        TextFormField(
          controller: widget.controller,
          obscureText: _obscure,
          keyboardType: TextInputType.visiblePassword,
          style: AppTextStyles.body(colors),
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.prefix,
            suffixIcon: IconButton(
              icon: Icon(
                _obscure ? LucideIcons.eye : LucideIcons.eyeOff,
                size: 20.sp,
                color: colors.grey500,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
        ),
      ],
    );
  }
}

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.controller,
    this.hint = 'Search',
    this.onChanged,
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: AppTextStyles.body(colors),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(LucideIcons.search, size: 20.sp, color: colors.grey500),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      ),
    );
  }
}

class AppTextArea extends StatelessWidget {
  const AppTextArea({
    super.key,
    this.controller,
    this.hint,
    this.label,
    this.minLines = 4,
  });

  final TextEditingController? controller;
  final String? hint;
  final String? label;
  final int minLines;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      hint: hint,
      label: label,
      maxLines: minLines,
    );
  }
}
