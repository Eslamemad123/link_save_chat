import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

class AppTheme {
  static const List<Color> primaryColors = [
    AppColors.brandBlue,
    AppColors.avatarGreen,
    AppColors.purplePrimary,
    AppColors.messageWarningYellowLight,
    AppColors.messageFailedRedLight,
  ];

  static ThemeData lightTheme([Color primary = AppColors.brandBlue]) {
    final softContainer = Color.lerp(primary, AppColors.white, 0.86)!;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      colorScheme: ColorScheme.light(
        primary: primary,
        onPrimary: AppColors.white,
        primaryContainer: softContainer,
        onPrimaryContainer: primary,
        surface: AppColors.surfaceLight,
      ),
    );
  }

  static ThemeData darkTheme([Color primary = AppColors.brandBlue]) {
    final softContainer = Color.lerp(primary, AppColors.backgroundDark, 0.72)!;
    final brightAccent = Color.lerp(primary, AppColors.white, 0.45)!;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      colorScheme: ColorScheme.dark(
        primary: primary,
        onPrimary: AppColors.white,
        primaryContainer: softContainer,
        onPrimaryContainer: brightAccent,
        surface: AppColors.surfaceDark,
      ),
    );
  }
}
