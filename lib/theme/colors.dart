// theme/colors.dart

import 'package:flutter/material.dart';

class AppColors {
  // Colores primarios - Verde corporativo (se mantiene en ambos modos)
  static const Color primary = Color(0xFF114733);
  static const Color primaryLight = Color(0xFF1A664C);
  static const Color primaryDark = Color(0xFF0D3A29);

  // Colores para modo CLARO
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF8F9FA);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF212529);
  static const Color lightTextSecondary = Color(0xFF6C757D);
  static const Color lightDivider = Color(0xFFE9ECEF);
  static const Color lightShadow = Color(0x1A000000); // Sombra clara

  static const Color darkBackground = Color(0xFF252525);
  static const Color darkSurface = Color(
    0xFF2D2D2D,
  ); // Un poco más claro que el fondo
  static const Color darkCard = Color(0xFF353535); // Más claro para contraste
  static const Color darkText = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFB0B0B0);
  static const Color darkDivider = Color(0xFF404040); // Ajustado para #252525
  static const Color darkShadow = Color(0x1AFFFFFF); // Sombra oscura

  // Colores de estado (comunes para ambos modos)
  static const Color success = Color(0xFF198754);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFDC3545);
  static const Color info = Color(0xFF0DCAF0);

  // Colores neutros
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;
}

class ThemeColors {
  static Color background(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
  }

  static Color surface(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
  }

  static Color card(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkCard
        : AppColors.lightCard;
  }

  static Color text(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkText
        : AppColors.lightText;
  }

  static Color textSecondary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
  }

  static Color divider(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkDivider
        : AppColors.lightDivider;
  }

  static Color shadow(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkShadow
        : AppColors.lightShadow;
  }
}
