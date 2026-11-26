import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../widgets/hilo_drawer.dart';
import '../widgets/hilo_input_bar.dart';
import '../widgets/hilo_logo.dart';
import 'chat_screen.dart';
import 'options_screen.dart';

class TutorialsScreen extends StatefulWidget {
  final bool isDark;
  final double fontScale;
  final VoidCallback onToggleTheme;
  final ValueChanged<double> onFontScaleChanged;

  const TutorialsScreen({
    super.key,
    required this.isDark,
    required this.fontScale,
    required this.onToggleTheme,
    required this.onFontScaleChanged,
  });

  @override
  State<TutorialsScreen> createState() => _TutorialsScreenState();
}

class _TutorialsScreenState extends State<TutorialsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _createController = TextEditingController();
  List<Map<String, dynamic>> _tutorials = [];

  @override
  void initState() {
    super.initState();
    _createController.addListener(() => setState(() {}));
    _loadTutorials();
  }

  @override
  void dispose() {
    _createController.dispose();
    super.dispose();
  }

  Future<void> _loadTutorials() async {
    final rows = await DatabaseService.getTutorials();
    setState(() => _tutorials = rows);
  }

  void _showTutorialDetail(Map<String, dynamic> tut) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(tut['title'] ?? 'Tutorial'),
        content: SingleChildScrollView(
          child: Text(
            tut['content'] ?? '',
            style: TextStyle(fontSize: 16 * widget.fontScale, height: 1.4),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final bgColor = isDark ? HiloColors.darkBackground : HiloColors.lightBackground;
    final textColor = isDark ? Colors.white : HiloColors.textDark;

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
        onOpenTutorials: () {},
        onOpenOptions: () {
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado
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
              const SizedBox(height: 10),
              const HiloLogo(size: 56),
              const SizedBox(height: 12),

              Text(
                'Estos son todos los Tutoriales que tienes\nahora mismo guardados.',
                style: TextStyle(
                  fontSize: 20 * widget.fontScale,
                  height: 1.25,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 18),

              // Cuadrícula de tarjetas grises
              Expanded(
                child: GridView.builder(
                  itemCount: _tutorials.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (context, index) {
                    final tut = _tutorials[index];
                    return GestureDetector(
                      onTap: () => _showTutorialDetail(tut),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white12 : HiloColors.cardGray,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        padding: const EdgeInsets.all(14),
                        alignment: Alignment.bottomRight,
                        child: Text(
                          tut['title'] ?? '',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 16 * widget.fontScale,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                            color: textColor,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              Text(
                'Podemos generar uno nuevo cuando tú\ngustes.',
                style: TextStyle(
                  fontSize: 19 * widget.fontScale,
                  height: 1.25,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 12),

              HiloInputBar(
                controller: _createController,
                hintText: 'Crear un tutorial...',
                isDark: isDark,
                onSubmitted: (topic) async {
                  _createController.clear();
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        initialMessage: 'Crea un tutorial paso a paso sobre: $topic',
                        isDark: isDark,
                        fontScale: widget.fontScale,
                        onToggleTheme: widget.onToggleTheme,
                        onFontScaleChanged: widget.onFontScaleChanged,
                      ),
                    ),
                  );
                  _loadTutorials();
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