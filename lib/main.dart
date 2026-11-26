import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HiloApp());
}

class HiloApp extends StatefulWidget {
  const HiloApp({super.key});

  @override
  State<HiloApp> createState() => _HiloAppState();
}

class _HiloAppState extends State<HiloApp> {
  bool _isDark = false;
  double _fontScale = 1.0;

  void _toggleTheme() => setState(() => _isDark = !_isDark);
  void _setFontScale(double scale) => setState(() => _fontScale = scale);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hilo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(
        isDark: _isDark,
        fontScale: _fontScale,
        onToggleTheme: _toggleTheme,
        onFontScaleChanged: _setFontScale,
      ),
    );
  }
}