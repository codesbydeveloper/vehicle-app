import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../helpers/app_decorations.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      margin: margin,
      padding: padding ?? EdgeInsets.all(AppSpacing.lg.w),
      decoration: AppDecorations.card(colors),
      child: child,
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.children,
    this.footer,
  });

  final String title;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: AppSpacing.lg.h),
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: AppDecorations.sectionCard(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.sectionTitle(colors)),
          SizedBox(height: AppSpacing.lg.h),
          ...children,
          if (footer != null) ...[
            SizedBox(height: AppSpacing.md.h),
            footer!,
          ],
        ],
      ),
    );
  }
}

class TwoColumnFields extends StatelessWidget {
  const TwoColumnFields({
    super.key,
    required this.left,
    required this.right,
    this.spacing,
  });

  final Widget left;
  final Widget right;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        SizedBox(width: spacing ?? AppSpacing.md.w),
        Expanded(child: right),
      ],
    );
  }
}

class SingleField extends StatelessWidget {
  const SingleField({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md.h),
      child: child,
    );
  }
}

class FieldSpacer extends StatelessWidget {
  const FieldSpacer({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(height: AppSpacing.md.h);
}
