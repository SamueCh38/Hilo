import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/hilo_logo.dart';
import '../widgets/hilo_input_bar.dart';
import 'chat_screen.dart';
import 'tutorials_screen.dart';
import 'options_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDark;
  final double fontScale;
  final VoidCallback onToggleTheme;
  final ValueChanged<double> onFontScaleChanged;

  const HomeScreen({
    super.key,
    required this.isDark,
    required this.fontScale,
    required this.onToggleTheme,
    required this.onFontScaleChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openChatWithQuery(String query) {
    _controller.clear();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          initialMessage: query,
          isDark: widget.isDark,
          fontScale: widget.fontScale,
          onToggleTheme: widget.onToggleTheme,
          onFontScaleChanged: widget.onFontScaleChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final bgColor = isDark ? HiloColors.darkBackground : HiloColors.lightBackground;
    final titleColor = isDark ? HiloColors.darkLogoTitle : HiloColors.navyPrimary;
    final actionColor = isDark ? Colors.white : HiloColors.accentBlue;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Column(
            children: [
              // Encabezado: HILO al centro y Modo Oscuro / Modo Claro a la derecha
              SizedBox(
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Center(
                      child: Text(
                        'HILO',
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 32 * widget.fontScale,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: widget.onToggleTheme,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isDark
                                  ? Icons.wb_sunny_outlined
                                  : Icons.nightlight_round,
                              size: 32,
                              color: isDark ? Colors.white : HiloColors.navyPrimary,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isDark ? 'Modo Claro' : 'Modo Oscuro',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.white : HiloColors.navyPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 2),

              // Logotipo central
              const HiloLogo(size: 112),
              const SizedBox(height: 36),

              // Saludo principal
              Text(
                '¿En qué te ayudaré hoy?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.white : HiloColors.accentBlue,
                  fontSize: 28 * widget.fontScale,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 32),

              // Barra "Inicia la conversación..."
              HiloInputBar(
                controller: _controller,
                hintText: 'Inicia la conversación...',
                isDark: isDark,
                onSubmitted: _openChatWithQuery,
              ),

              const Spacer(flex: 3),

              // Accesos inferiores: Tutoriales (izquierda) y Opciones (derecha)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _BottomShortcut(
                    icon: Icons.description_outlined,
                    label: 'Tutoriales',
                    color: actionColor,
                    fontScale: widget.fontScale,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TutorialsScreen(
                            isDark: isDark,
                            fontScale: widget.fontScale,
                            onToggleTheme: widget.onToggleTheme,
                            onFontScaleChanged: widget.onFontScaleChanged,
                          ),
                        ),
                      );
                    },
                  ),
                  _BottomShortcut(
                    icon: Icons.settings_outlined,
                    label: 'Opciones',
                    color: actionColor,
                    fontScale: widget.fontScale,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => OptionsScreen(
                            isDark: isDark,
                            fontScale: widget.fontScale,
                            onToggleTheme: widget.onToggleTheme,
                            onFontScaleChanged: widget.onFontScaleChanged,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomShortcut extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final double fontScale;
  final VoidCallback onTap;

  const _BottomShortcut({
    required this.icon,
    required this.label,
    required this.color,
    required this.fontScale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 58, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 18 * fontScale,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}