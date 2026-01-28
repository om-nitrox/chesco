import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bgPageDark,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.dark(
      primary: AppColors.accentGreen,
      background: AppColors.bgPageDark,
    ),
  );
}
