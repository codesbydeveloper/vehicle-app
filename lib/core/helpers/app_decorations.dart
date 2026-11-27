import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../config/app_radius.dart';

class AppShadows {
  AppShadows._();

  static List<BoxShadow> card(AppColors colors) => [
        BoxShadow(
          color: colors.shadow,
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> light(AppColors colors) => [
        BoxShadow(
          color: colors.shadow,
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];
}

class AppDecorations {
  AppDecorations._();

  static BoxDecoration card(AppColors colors) => BoxDecoration(
        color: Colors.yellow.shade50,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.card(colors),
      );

  static BoxDecoration sectionCard(AppColors colors) => BoxDecoration(
        color: colors.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      );

  static BoxDecoration goldButton(AppColors colors) => BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.goldGradientStart, colors.goldGradientEnd],
        ),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      );
}
