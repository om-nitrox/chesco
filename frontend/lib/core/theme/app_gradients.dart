import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppGradients {
  static const primaryButton = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.accentGreen,
      Color(0xFF1F7F74),
    ],
  );

  static const premium = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.accentYellow,
      Color(0xFFFFB703),
    ],
  );

  static const danger = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.accentRed,
      Color(0xFFB91C1C),
    ],
  );

  static const card = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.bgCard,
      AppColors.bgPanelDark,
    ],
  );
}
