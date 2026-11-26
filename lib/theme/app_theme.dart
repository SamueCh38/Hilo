import 'package:flutter/material.dart';

class HiloColors {
  // Modo Claro (Pantalla 1, 3, 4, 5, 7, 8)
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color navyPrimary = Color(0xFF28425E);
  static const Color accentBlue = Color(0xFF569DF8);
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textMuted = Color(0xFF7A7A7A);
  static const Color cardGray = Color(0xFFE6E7E9);
  static const Color drawerBlue = Color(0xFFBCD6E2);

  // Modo Oscuro (Pantalla 2)
  static const Color darkBackground = Color(0xFF28425E);
  static const Color darkLogoTitle = Color(0xFF8C857B);
  static const Color darkInputFill = Color(0xFF233A53);
}

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: HiloColors.lightBackground,
    primaryColor: HiloColors.accentBlue,
    fontFamily: 'Roboto',
    colorScheme: const ColorScheme.light(
      primary: HiloColors.accentBlue,
      secondary: HiloColors.navyPrimary,
      surface: HiloColors.lightBackground,
    ),
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: HiloColors.darkBackground,
    primaryColor: HiloColors.accentBlue,
    fontFamily: 'Roboto',
    colorScheme: const ColorScheme.dark(
      primary: HiloColors.accentBlue,
      secondary: Colors.white,
      surface: HiloColors.darkBackground,
    ),
  );
}