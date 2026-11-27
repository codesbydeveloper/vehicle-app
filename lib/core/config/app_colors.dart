import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primaryGold,
    required this.darkGreen,
    required this.armyGreen,
    required this.white,
    required this.black,
    required this.grey50,
    required this.grey100,
    required this.grey200,
    required this.grey300,
    required this.grey400,
    required this.grey500,
    required this.grey600,
    required this.grey700,
    required this.background,
    required this.cardColor,
    required this.error,
    required this.success,
    required this.warning,
    required this.info,
    required this.navyBlue,
    required this.navyCard,
    required this.goldGradientStart,
    required this.goldGradientEnd,
    required this.drawerActiveBg,
    required this.drawerSubMenuBg,
    required this.summaryCream,
    required this.fmcGreen,
    required this.pmcOrange,
    required this.nmcRed,
    required this.loginHint,
    required this.border,
    required this.shadow,
  });

  final Color primaryGold;
  final Color darkGreen;
  final Color armyGreen;
  final Color white;
  final Color black;
  final Color grey50;
  final Color grey100;
  final Color grey200;
  final Color grey300;
  final Color grey400;
  final Color grey500;
  final Color grey600;
  final Color grey700;
  final Color background;
  final Color cardColor;
  final Color error;
  final Color success;
  final Color warning;
  final Color info;
  final Color navyBlue;
  final Color navyCard;
  final Color goldGradientStart;
  final Color goldGradientEnd;
  final Color drawerActiveBg;
  final Color drawerSubMenuBg;
  final Color summaryCream;
  final Color fmcGreen;
  final Color pmcOrange;
  final Color nmcRed;
  final Color loginHint;
  final Color border;
  final Color shadow;

  static const light = AppColors(
    primaryGold: Color(0xFFD4A35D),
    darkGreen: Color(0xFF1A2314),
    armyGreen: Color(0xFF2D3921),
    white: Color(0xFFFFFFFF),
    black: Color(0xFF1A1A1A),
    grey50: Color(0xFFFAFAFA),
    grey100: Color(0xFFF5F5F5),
    grey200: Color(0xFFEEEEEE),
    grey300: Color(0xFFE0E0E0),
    grey400: Color(0xFFBDBDBD),
    grey500: Color(0xFF9E9E9E),
    grey600: Color(0xFF757575),
    grey700: Color(0xFF616161),
    background: Color(0xFFF8F8F8),
    cardColor: Color(0xFFFFFFFF),
    error: Color(0xFFF44336),
    success: Color(0xFF4CAF50),
    warning: Color(0xFFFF9800),
    info: Color(0xFF2196F3),
    navyBlue: Color(0xFF0A192F),
    navyCard: Color(0xFF112240),
    goldGradientStart: Color(0xFFD4AF37),
    goldGradientEnd: Color(0xFFC49A2E),
    drawerActiveBg: Color(0xFFE8F5E9),
    drawerSubMenuBg: Color(0xFFF1F8F4),
    summaryCream: Color(0xFFFFF8E7),
    fmcGreen: Color(0xFF4CAF50),
    pmcOrange: Color(0xFFFF9800),
    nmcRed: Color(0xFFF44336),
    loginHint: Color(0xFF94A3B8),
    border: Color(0xFFE0E0E0),
    shadow: Color(0x1A000000),
  );

  static const dark = AppColors(
    primaryGold: Color(0xFFD4A35D),
    darkGreen: Color(0xFF0D1209),
    armyGreen: Color(0xFF1E2A16),
    white: Color(0xFFFFFFFF),
    black: Color(0xFFF5F5F5),
    grey50: Color(0xFF1E1E1E),
    grey100: Color(0xFF2A2A2A),
    grey200: Color(0xFF333333),
    grey300: Color(0xFF424242),
    grey400: Color(0xFF616161),
    grey500: Color(0xFF757575),
    grey600: Color(0xFF9E9E9E),
    grey700: Color(0xFFBDBDBD),
    background: Color(0xFF121212),
    cardColor: Color(0xFF1E1E1E),
    error: Color(0xFFEF5350),
    success: Color(0xFF66BB6A),
    warning: Color(0xFFFFB74D),
    info: Color(0xFF42A5F5),
    navyBlue: Color(0xFF050D1A),
    navyCard: Color(0xFF0A1628),
    goldGradientStart: Color(0xFFD4A35D),
    goldGradientEnd: Color(0xFFE8C07A),
    drawerActiveBg: Color(0xFF1B2E1B),
    drawerSubMenuBg: Color(0xFF152015),
    summaryCream: Color(0xFF2A2418),
    fmcGreen: Color(0xFF66BB6A),
    pmcOrange: Color(0xFFFFB74D),
    nmcRed: Color(0xFFEF5350),
    loginHint: Color(0xFF6B7A99),
    border: Color(0xFF424242),
    shadow: Color(0x40000000),
  );

  @override
  AppColors copyWith({
    Color? primaryGold,
    Color? darkGreen,
    Color? armyGreen,
    Color? white,
    Color? black,
    Color? grey50,
    Color? grey100,
    Color? grey200,
    Color? grey300,
    Color? grey400,
    Color? grey500,
    Color? grey600,
    Color? grey700,
    Color? background,
    Color? cardColor,
    Color? error,
    Color? success,
    Color? warning,
    Color? info,
    Color? navyBlue,
    Color? navyCard,
    Color? goldGradientStart,
    Color? goldGradientEnd,
    Color? drawerActiveBg,
    Color? drawerSubMenuBg,
    Color? summaryCream,
    Color? fmcGreen,
    Color? pmcOrange,
    Color? nmcRed,
    Color? loginHint,
    Color? border,
    Color? shadow,
  }) {
    return AppColors(
      primaryGold: primaryGold ?? this.primaryGold,
      darkGreen: darkGreen ?? this.darkGreen,
      armyGreen: armyGreen ?? this.armyGreen,
      white: white ?? this.white,
      black: black ?? this.black,
      grey50: grey50 ?? this.grey50,
      grey100: grey100 ?? this.grey100,
      grey200: grey200 ?? this.grey200,
      grey300: grey300 ?? this.grey300,
      grey400: grey400 ?? this.grey400,
      grey500: grey500 ?? this.grey500,
      grey600: grey600 ?? this.grey600,
      grey700: grey700 ?? this.grey700,
      background: background ?? this.background,
      cardColor: cardColor ?? this.cardColor,
      error: error ?? this.error,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      navyBlue: navyBlue ?? this.navyBlue,
      navyCard: navyCard ?? this.navyCard,
      goldGradientStart: goldGradientStart ?? this.goldGradientStart,
      goldGradientEnd: goldGradientEnd ?? this.goldGradientEnd,
      drawerActiveBg: drawerActiveBg ?? this.drawerActiveBg,
      drawerSubMenuBg: drawerSubMenuBg ?? this.drawerSubMenuBg,
      summaryCream: summaryCream ?? this.summaryCream,
      fmcGreen: fmcGreen ?? this.fmcGreen,
      pmcOrange: pmcOrange ?? this.pmcOrange,
      nmcRed: nmcRed ?? this.nmcRed,
      loginHint: loginHint ?? this.loginHint,
      border: border ?? this.border,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primaryGold: Color.lerp(primaryGold, other.primaryGold, t)!,
      darkGreen: Color.lerp(darkGreen, other.darkGreen, t)!,
      armyGreen: Color.lerp(armyGreen, other.armyGreen, t)!,
      white: Color.lerp(white, other.white, t)!,
      black: Color.lerp(black, other.black, t)!,
      grey50: Color.lerp(grey50, other.grey50, t)!,
      grey100: Color.lerp(grey100, other.grey100, t)!,
      grey200: Color.lerp(grey200, other.grey200, t)!,
      grey300: Color.lerp(grey300, other.grey300, t)!,
      grey400: Color.lerp(grey400, other.grey400, t)!,
      grey500: Color.lerp(grey500, other.grey500, t)!,
      grey600: Color.lerp(grey600, other.grey600, t)!,
      grey700: Color.lerp(grey700, other.grey700, t)!,
      background: Color.lerp(background, other.background, t)!,
      cardColor: Color.lerp(cardColor, other.cardColor, t)!,
      error: Color.lerp(error, other.error, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      navyBlue: Color.lerp(navyBlue, other.navyBlue, t)!,
      navyCard: Color.lerp(navyCard, other.navyCard, t)!,
      goldGradientStart: Color.lerp(goldGradientStart, other.goldGradientStart, t)!,
      goldGradientEnd: Color.lerp(goldGradientEnd, other.goldGradientEnd, t)!,
      drawerActiveBg: Color.lerp(drawerActiveBg, other.drawerActiveBg, t)!,
      drawerSubMenuBg: Color.lerp(drawerSubMenuBg, other.drawerSubMenuBg, t)!,
      summaryCream: Color.lerp(summaryCream, other.summaryCream, t)!,
      fmcGreen: Color.lerp(fmcGreen, other.fmcGreen, t)!,
      pmcOrange: Color.lerp(pmcOrange, other.pmcOrange, t)!,
      nmcRed: Color.lerp(nmcRed, other.nmcRed, t)!,
      loginHint: Color.lerp(loginHint, other.loginHint, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
