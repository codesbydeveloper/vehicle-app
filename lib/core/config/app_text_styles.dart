import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle display(AppColors colors) => GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: colors.black,
        height: 1.2,
      );

  static TextStyle headline(AppColors colors) => GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: colors.black,
        height: 1.3,
      );

  static TextStyle title(AppColors colors) => GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: colors.black,
        height: 1.4,
      );

  static TextStyle body(AppColors colors) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: colors.black,
        height: 1.5,
      );

  static TextStyle bodyMedium(AppColors colors) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: colors.black,
        height: 1.5,
      );

  static TextStyle caption(AppColors colors) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: colors.grey600,
        height: 1.4,
      );

  static TextStyle button(AppColors colors) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: colors.black,
        letterSpacing: 0.5,
      );

  static TextStyle label(AppColors colors) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: colors.grey700,
        height: 1.3,
      );

  static TextStyle sectionTitle(AppColors colors) => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: colors.black,
      );
}
