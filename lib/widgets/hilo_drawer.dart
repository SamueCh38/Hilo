import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HiloDrawer extends StatelessWidget {
  final VoidCallback onNewRequest;
  final VoidCallback onOpenTutorials;
  final VoidCallback onOpenOptions;

  const HiloDrawer({
    super.key,
    required this.onNewRequest,
    required this.onOpenTutorials,
    required this.onOpenOptions,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width * 0.54;
    return Drawer(
      width: width < 210 ? 210 : width,
      backgroundColor: HiloColors.drawerBlue,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Botón X superior izquierdo
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(
                  Icons.close,
                  size: 40,
                  color: HiloColors.navyPrimary,
                ),
              ),
              const SizedBox(height: 64),
              // Opción 1: Nueva petición
              _DrawerMenuItem(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'Nueva\npetición',
                onTap: () {
                  Navigator.of(context).pop();
                  onNewRequest();
                },
              ),
              const SizedBox(height: 36),
              // Opción 2: Tutoriales
              _DrawerMenuItem(
                icon: Icons.description_outlined,
                label: 'Tutoriales',
                onTap: () {
                  Navigator.of(context).pop();
                  onOpenTutorials();
                },
              ),
              const Spacer(),
              // Opción 3: Opciones (en la parte inferior)
              _DrawerMenuItem(
                icon: Icons.settings_outlined,
                label: 'Opciones',
                onTap: () {
                  Navigator.of(context).pop();
                  onOpenOptions();
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          Icon(icon, size: 36, color: HiloColors.navyPrimary),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: HiloColors.navyPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
