import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../widgets/hilo_drawer.dart';
import '../widgets/hilo_input_bar.dart';
import '../widgets/hilo_logo.dart';
import 'chat_screen.dart';
import 'tutorials_screen.dart';

class OptionsScreen extends StatefulWidget {
  final bool isDark;
  final double fontScale;
  final VoidCallback onToggleTheme;
  final ValueChanged<double> onFontScaleChanged;

  const OptionsScreen({
    super.key,
    required this.isDark,
    required this.fontScale,
    required this.onToggleTheme,
    required this.onFontScaleChanged,
  });

  @override
  State<OptionsScreen> createState() => _OptionsScreenState();
}

class _OptionsScreenState extends State<OptionsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _changeController = TextEditingController();
  Map<String, dynamic>? _profile;

  @override
  void initState() {
    super.initState();
    _changeController.addListener(() => setState(() {}));
    _loadProfile();
  }

  @override
  void dispose() {
    _changeController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final data = await DatabaseService.getProfile();
    setState(() => _profile = data);
  }

  Future<void> _editField(String column, String title, String currentVal) async {
    final ctrl = TextEditingController(text: currentVal);
    final updated = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Editar $title'),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (updated != null && updated.isNotEmpty) {
      await DatabaseService.updateProfileField(column, updated);
      await _loadProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final bgColor = isDark ? HiloColors.darkBackground : HiloColors.lightBackground;
    final textColor = isDark ? Colors.white : HiloColors.textDark;
    final iconColor = isDark ? Colors.white : Colors.black;

    final whoAmI = _profile?['who_am_i'] ?? '';
    final preferences = _profile?['preferences'] ?? '';
    final importantInfo = _profile?['important_info'] ?? '';

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: bgColor,
      drawer: HiloDrawer(
        onNewRequest: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ChatScreen(
                isDark: isDark,
                fontScale: widget.fontScale,
                onToggleTheme: widget.onToggleTheme,
                onFontScaleChanged: widget.onFontScaleChanged,
              ),
            ),
          );
        },
        onOpenTutorials: () {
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
        onOpenOptions: () {},
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _scaffoldKey.currentState?.openDrawer(),
                    child: Icon(
                      Icons.menu,
                      size: 38,
                      color: isDark ? Colors.white : HiloColors.navyPrimary,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'HILO',
                        style: TextStyle(
                          color: isDark ? Colors.white : HiloColors.navyPrimary,
                          fontSize: 30 * widget.fontScale,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 38),
                ],
              ),
              const SizedBox(height: 8),
              const HiloLogo(size: 56),
              const SizedBox(height: 10),

              Text(
                'Esta es la información que puedo\ncambiar, puedes presionarla o pedirme\nque la cambie.',
                style: TextStyle(
                  fontSize: 19 * widget.fontScale,
                  height: 1.25,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 16),

              Expanded(
                child: ListView(
                  children: [
                    _OptionBlock(
                      icon: Icons.person_outline,
                      title: '¿Quién soy?',
                      body: whoAmI,
                      iconColor: iconColor,
                      textColor: textColor,
                      fontScale: widget.fontScale,
                      onTap: () => _editField('who_am_i', '¿Quién soy?', whoAmI),
                    ),
                    const SizedBox(height: 16),
                    _OptionBlock(
                      icon: Icons.check_circle_outline,
                      title: 'Lo que prefiero',
                      body: preferences,
                      iconColor: iconColor,
                      textColor: textColor,
                      fontScale: widget.fontScale,
                      onTap: () =>
                          _editField('preferences', 'Lo que prefiero', preferences),
                    ),
                    const SizedBox(height: 16),
                    _OptionBlock(
                      icon: Icons.error_outline,
                      title: 'Lo importante',
                      body: importantInfo,
                      iconColor: iconColor,
                      textColor: textColor,
                      fontScale: widget.fontScale,
                      onTap: () => _editField(
                          'important_info', 'Lo importante', importantInfo),
                    ),
                  ],
                ),
              ),

              Text(
                'Solo dime si quieres que cambie algún\ndato y con gusto puedo hacerlo.',
                style: TextStyle(
                  fontSize: 19 * widget.fontScale,
                  height: 1.25,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 12),

              HiloInputBar(
                controller: _changeController,
                hintText: 'Cambiar información...',
                isDark: isDark,
                onSubmitted: (request) async {
                  _changeController.clear();
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        initialMessage: 'Actualiza mi información de perfil: $request',
                        isDark: isDark,
                        fontScale: widget.fontScale,
                        onToggleTheme: widget.onToggleTheme,
                        onFontScaleChanged: widget.onFontScaleChanged,
                      ),
                    ),
                  );
                  _loadProfile();
                },
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionBlock extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color iconColor;
  final Color textColor;
  final double fontScale;
  final VoidCallback onTap;

  const _OptionBlock({
    required this.icon,
    required this.title,
    required this.body,
    required this.iconColor,
    required this.textColor,
    required this.fontScale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 74, color: iconColor),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 22 * fontScale,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 14.5 * fontScale,
                    height: 1.25,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}