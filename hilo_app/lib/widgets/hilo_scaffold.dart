import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// Estructura común de las pantallas: encabezado "HILO", menú lateral y aviso sin conexión.
class HiloScaffold extends StatelessWidget {
  const HiloScaffold({
    super.key,
    required this.body,
    this.showMenu = true,
    this.showThemeToggle = false,
  });

  final Widget body;
  final bool showMenu;
  final bool showThemeToggle;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      drawer: showMenu ? const SideMenu() : null,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  SizedBox(
                    width: 96,
                    child: showMenu
                        ? Builder(
                            builder: (ctx) => Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton(
                                iconSize: 38,
                                tooltip: 'Menú',
                                icon: const Icon(Icons.menu),
                                onPressed: () => Scaffold.of(ctx).openDrawer(),
                              ),
                            ),
                          )
                        : null,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'HILO',
                        style: TextStyle(
                          fontSize: 28,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : HiloColors.navy,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 96,
                    child: showThemeToggle
                        ? InkWell(
                            onTap: () => state.setDark(!state.isDark),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                                    size: 34,
                                    color: isDark ? Colors.white : HiloColors.navy,
                                  ),
                                  Text(
                                    isDark ? 'Modo Claro' : 'Modo Oscuro',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? Colors.white : HiloColors.navy,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
            if (!state.isOnline)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                color: Colors.amber.shade200,
                child: const Text(
                  'Sin conexión · puedes ver tus Tutoriales guardados',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                ),
              ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// Menú lateral (pantalla 6): Nueva petición, Tutoriales y Opciones.
class SideMenu extends StatelessWidget {
  const SideMenu({super.key});

  void _go(BuildContext context, String route) {
    final current = ModalRoute.of(context)?.settings.name;
    final nav = Navigator.of(context);
    nav.pop(); // cierra el menú
    if (current == route) return;
    if (current == '/' || current == null) {
      nav.pushNamed(route);
    } else {
      nav.pushReplacementNamed(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.of(context).size.width * 0.5).clamp(190.0, 300.0);
    return Drawer(
      width: width,
      backgroundColor: HiloColors.sidebar,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              iconSize: 44,
              padding: const EdgeInsets.all(14),
              tooltip: 'Cerrar menú',
              icon: const Icon(Icons.close, color: HiloColors.sidebarText),
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 40),
            _MenuItem(
              icon: Icons.chat_outlined,
              label: 'Nueva petición',
              onTap: () {
                context.read<AppState>().startNewChat();
                final nav = Navigator.of(context);
                nav.pop();
                nav.popUntil((r) => r.isFirst);
              },
            ),
            const SizedBox(height: 28),
            _MenuItem(
              icon: Icons.article_outlined,
              label: 'Tutoriales',
              onTap: () => _go(context, '/tutorials'),
            ),
            const Spacer(),
            _MenuItem(
              icon: Icons.settings_outlined,
              label: 'Opciones',
              onTap: () => _go(context, '/options'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 52, color: HiloColors.sidebarText),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: const TextStyle(fontSize: 17, color: HiloColors.sidebarText)),
            ),
          ],
        ),
      ),
    );
  }
}
