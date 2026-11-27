import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_spacing.dart';
import '../providers/login_provider.dart';
import 'login/widgets/login_feature_bar_widget.dart';
import 'login/widgets/login_form_card_widget.dart';
import 'login/widgets/login_header_widget.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final form = ref.watch(loginFormProvider);

    return Scaffold(
      backgroundColor: colors.navyBlue,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LoginHeaderWidget(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
              child: ReactiveForm(
                formGroup: form,
                child: Column(
                  children: [
                    const LoginSystemName(),
                    LoginFormCardWidget(form: form),
                    SizedBox(height: AppSpacing.lg.h),
                    const LoginFeatureBarWidget(),
                    SizedBox(height: AppSpacing.xxl.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
