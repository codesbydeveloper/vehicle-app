import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../../../core/config/app_colors.dart';
import '../../../../../../core/config/app_radius.dart';
import '../../../../../../core/config/app_spacing.dart';
import '../../../../../../core/config/app_text_styles.dart';
import '../../../../../../core/router/app_router.dart';
import '../../../../../../core/widgets/buttons/app_button.dart';
import '../../../../../../core/widgets/common/common_widgets.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../providers/auth_controller.dart';

class LoginFormCardWidget extends ConsumerWidget {
  const LoginFormCardWidget({super.key, required this.form});

  final FormGroup form;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    ref.listen(authControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (_) {
          final isAuthenticated = ref.read(currentUserProvider) != null;
          if ((previous?.isLoading ?? false) &&
              isAuthenticated &&
              context.mounted) {
            context.go(AppRoutes.dashboard);
          }
        },
        error: (error, _) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error.toString())),
            );
          }
        },
      );
    });

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.xxl.w),
      decoration: BoxDecoration(
        color: colors.navyCard,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colors.loginHint.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome Back!',
            style: GoogleFonts.inter(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: colors.white,
            ),
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            'Please sign in to continue',
            style: AppTextStyles.body(
              colors,
            ).copyWith(color: colors.loginHint, fontSize: 13.sp),
          ),
          SizedBox(height: AppSpacing.xxl.h),
          _DarkField(
            formControlName: 'username',
            hint: 'Username / Email',
            prefix: Icon(
              LucideIcons.user,
              color: colors.loginHint,
              size: 20.sp,
            ),
          ),
          SizedBox(height: AppSpacing.lg.h),
          const _DarkPasswordField(formControlName: 'password'),
          SizedBox(height: AppSpacing.lg.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ReactiveFormConsumer(
                builder: (context, form, child) => RememberMeCheckbox(
                  value: form.control('rememberMe').value as bool? ?? false,
                  onChanged: (v) => form.control('rememberMe').value = v,
                ),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Forgot Password?',
                  style: AppTextStyles.caption(colors).copyWith(
                    color: colors.primaryGold,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xxl.h),
          PrimaryButton(
            label: isLoading ? 'Signing in...' : 'Log In',
            onPressed: isLoading
                ? null
                : () async {
                    form.markAllAsTouched();
                    if (!form.valid) return;

                    await ref.read(authControllerProvider.notifier).login(
                          identifier: form.control('username').value as String,
                          password: form.control('password').value as String,
                          rememberMe:
                              form.control('rememberMe').value as bool? ?? false,
                        );
                  },
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.06, end: 0);
  }
}

class _DarkField extends StatelessWidget {
  const _DarkField({
    required this.formControlName,
    required this.hint,
    this.prefix,
  });

  final String formControlName;
  final String hint;
  final Widget? prefix;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ReactiveTextField<String>(
      formControlName: formControlName,
      style: AppTextStyles.body(colors).copyWith(color: colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: colors.loginHint, fontSize: 14.sp),
        prefixIcon: prefix,
        filled: true,
        fillColor: colors.navyBlue,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(
            color: colors.loginHint.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: colors.primaryGold, width: 1.2),
        ),
      ),
    );
  }
}

class _DarkPasswordField extends StatefulWidget {
  const _DarkPasswordField({required this.formControlName});

  final String formControlName;

  @override
  State<_DarkPasswordField> createState() => _DarkPasswordFieldState();
}

class _DarkPasswordFieldState extends State<_DarkPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ReactiveTextField<String>(
      formControlName: widget.formControlName,
      obscureText: _obscure,
      style: AppTextStyles.body(colors).copyWith(color: colors.white),
      decoration: InputDecoration(
        hintText: 'Password',
        hintStyle: TextStyle(color: colors.loginHint, fontSize: 14.sp),
        prefixIcon: Icon(
          LucideIcons.lock,
          color: colors.loginHint,
          size: 20.sp,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _obscure ? LucideIcons.eyeOff : LucideIcons.eye,
            color: colors.loginHint,
            size: 20.sp,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
        filled: true,
        fillColor: colors.navyBlue,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(
            color: colors.loginHint.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: colors.primaryGold, width: 1.2),
        ),
      ),
    );
  }
}
