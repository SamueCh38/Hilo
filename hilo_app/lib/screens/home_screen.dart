import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/chat_message.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/hilo_logo.dart';
import '../widgets/hilo_scaffold.dart';
import '../widgets/input_bar.dart';
import '../widgets/simple_markdown.dart';

/// Pantallas 1 y 2 (inicio claro/oscuro) y 3 a 5 (chat).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scroll = ScrollController();
  int _lastCount = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final empty = state.messages.isEmpty;

    if (state.messages.length != _lastCount || state.busy) {
      _lastCount = state.messages.length;
      _scrollDown();
    }

    if (empty) {
      return HiloScaffold(
        showMenu: false,
        showThemeToggle: true,
        body: Column(
          children: [
            const Spacer(flex: 2),
            const HiloLogo(size: 130),
            const SizedBox(height: 36),
            Text(
              '¿En qué te ayudaré hoy?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                color: isDark ? Colors.white : HiloColors.blue,
              ),
            ),
            const SizedBox(height: 36),
            HiloInputBar(
              hint: 'Inicia la conversación...',
              enabled: !state.busy,
              onSubmit: state.sendMessage,
            ),
            const Spacer(flex: 3),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Shortcut(
                    icon: Icons.article_outlined,
                    label: 'Tutoriales',
                    onTap: () => Navigator.of(context).pushNamed('/tutorials'),
                  ),
                  _Shortcut(
                    icon: Icons.settings_outlined,
                    label: 'Opciones',
                    onTap: () => Navigator.of(context).pushNamed('/options'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return HiloScaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              children: [
                for (final m in state.messages)
                  m.sender == Sender.user ? _UserMessage(m) : _HiloMessage(m),
                if (state.busy)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 3)),
                        SizedBox(width: 12),
                        Text('Hilo está pensando...', style: TextStyle(fontSize: 16)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          HiloInputBar(
            hint: 'Sigue el hilo...',
            enabled: !state.busy,
            onSubmit: state.sendMessage,
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? Colors.white : HiloColors.blue;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: color),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(fontSize: 17, color: color)),
          ],
        ),
      ),
    );
  }
}

class _UserMessage extends StatelessWidget {
  const _UserMessage(this.message);
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        margin: const EdgeInsets.only(bottom: 20, top: 4),
        child: Text(
          message.text,
          textAlign: TextAlign.right,
          style: TextStyle(fontSize: 16, color: Theme.of(context).hintColor),
        ),
      ),
    );
  }
}

class _HiloMessage extends StatelessWidget {
  const _HiloMessage(this.message);
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HiloLogo(size: 44),
          const SizedBox(height: 8),
          SimpleMarkdown(message.text),
          if (message.canSave && !message.dismissed) ...[
            const SizedBox(height: 12),
            if (message.saved)
              const Row(
                children: [
                  Icon(Icons.check_circle, color: HiloColors.blue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('Guardado en Tutoriales. Lo podrás leer sin internet.',
                        style: TextStyle(fontSize: 16)),
                  ),
                ],
              )
            else ...[
              const Text(
                '¿Quieres que guardemos esto como un tutorial para tenerlo listo sin gastar datos?',
                style: TextStyle(fontSize: 16, color: HiloColors.blue),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  FilledButton(
                    onPressed: () => state.saveTutorialFrom(message),
                    child: const Text('Sí, guardar'),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () => state.dismissSave(message),
                    child: const Text('Ahora no', style: TextStyle(fontSize: 17)),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
