import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/gemini_service.dart';
import '../theme/app_theme.dart';
import '../widgets/hilo_drawer.dart';
import '../widgets/hilo_input_bar.dart';
import '../widgets/hilo_logo.dart';
import 'tutorials_screen.dart';
import 'options_screen.dart';

class _ChatTurn {
  final String userMessage;
  final HiloChatReply reply;
  bool savedAsTutorial;

  _ChatTurn({
    required this.userMessage,
    required this.reply,
    this.savedAsTutorial = false,
  });
}

class ChatScreen extends StatefulWidget {
  final String? initialMessage;
  final bool isDark;
  final double fontScale;
  final VoidCallback onToggleTheme;
  final ValueChanged<double> onFontScaleChanged;

  const ChatScreen({
    super.key,
    this.initialMessage,
    required this.isDark,
    required this.fontScale,
    required this.onToggleTheme,
    required this.onFontScaleChanged,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _inputController = TextEditingController();
  final List<_ChatTurn> _turns = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _inputController.addListener(() => setState(() {}));
    if (widget.initialMessage != null && widget.initialMessage!.trim().isNotEmpty) {
      _sendMessage(widget.initialMessage!.trim());
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String text) async {
    _inputController.clear();
    setState(() => _loading = true);

    final reply = await GeminiService.askHilo(text);
    setState(() {
      _turns.add(_ChatTurn(userMessage: text, reply: reply));
      _loading = false;
    });
  }

  Future<void> _saveTurnAsTutorial(_ChatTurn turn) async {
    if (turn.savedAsTutorial) return;
    await DatabaseService.saveTutorial(
      turn.reply.suggestedTitle,
      turn.reply.text,
    );
    setState(() => turn.savedAsTutorial = true);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Guardado en Tutoriales para uso sin conexión')),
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
        onNewRequest: () => setState(() => _turns.clear()),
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
        child: Column(
          children: [
            // Barra superior con menú hamburguesa y HILO
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Row(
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
            ),

            // Conversación
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                itemCount: _turns.length + (_loading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_loading && index == _turns.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final turn = _turns[index];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Mensaje del usuario a la derecha
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 48, bottom: 16),
                          child: Text(
                            turn.userMessage,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 18 * widget.fontScale,
                              color: isDark
                                  ? Colors.white70
                                  : const Color(0xFF757575),
                            ),
                          ),
                        ),
                      ),

                      // Logo pequeño de Hilo sobre la respuesta
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: HiloLogo(size: 56),
                        ),
                      ),

                      // Cuerpo de la respuesta
                      Text(
                        turn.reply.text,
                        style: TextStyle(
                          fontSize: 19 * widget.fontScale,
                          height: 1.32,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Pregunta de guardado en Tutoriales + acción táctil
                      GestureDetector(
                        onTap: () => _saveTurnAsTutorial(turn),
                        child: Text(
                          turn.savedAsTutorial
                              ? '✓ Guardado en Tutoriales (disponible sin conexión)'
                              : turn.reply.offerSavePrompt,
                          style: TextStyle(
                            fontSize: 18 * widget.fontScale,
                            height: 1.28,
                            color: turn.savedAsTutorial
                                ? HiloColors.accentBlue
                                : (isDark
                                    ? Colors.white60
                                    : const Color(0xFFBDBDBD)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),
            ),

            // Barra "Sigue el hilo..."
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
              child: HiloInputBar(
                controller: _inputController,
                hintText: 'Sigue el hilo...',
                isDark: isDark,
                onSubmitted: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}