import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';

class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(color: context.appColors.border, height: 1);
  }
}

class EmptyWidget extends StatelessWidget {
  const EmptyWidget({super.key, this.message = 'No data available'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(message, style: AppTextStyles.body(context.appColors)),
    );
  }
}

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class RememberMeCheckbox extends StatelessWidget {
  const RememberMeCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 20.w,
          height: 20.w,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: colors.primaryGold,
            checkColor: colors.white,
            side: BorderSide(color: colors.primaryGold),
          ),
        ),
        SizedBox(width: AppSpacing.sm.w),
        Text('Remember Me', style: AppTextStyles.caption(colors).copyWith(color: colors.white)),
      ],
    );
  }
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.size, this.onTap});

  final double? size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: (size ?? 24).r,
        backgroundColor: colors.primaryGold,
        child: Icon(Icons.person, color: colors.white, size: (size ?? 24).sp),
      ),
    );
  }
}
