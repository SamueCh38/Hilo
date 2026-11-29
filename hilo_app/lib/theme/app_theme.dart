import 'package:flutter/material.dart';

class HiloColors {
  static const navy = Color(0xFF2C4A6B); // título "HILO" en modo claro
  static const nightBg = Color(0xFF2B4764); // fondo modo oscuro
  static const blue = Color(0xFF5B9BF0); // borde de la barra y acentos
  static const sidebar = Color(0xFFB9D7E3); // menú lateral
  static const sidebarText = Color(0xFF1B2B3A);
  static const cardLight = Color(0xFFE9E9E9);
  static const cardDark = Color(0xFF3A5878);
}

class AppTheme {
  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final bg = isDark ? HiloColors.nightBg : Colors.white;
    final fg = isDark ? Colors.white : Colors.black87;
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: HiloColors.blue, brightness: b),
      textTheme: ThemeData(brightness: b).textTheme.apply(bodyColor: fg, displayColor: fg),
      appBarTheme: AppBarTheme(backgroundColor: bg, foregroundColor: fg, elevation: 0),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: HiloColors.blue,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 56),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
