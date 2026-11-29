import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tutorial.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/hilo_logo.dart';
import '../widgets/hilo_scaffold.dart';
import '../widgets/input_bar.dart';
import '../widgets/simple_markdown.dart';

/// Pantalla 7: biblioteca de tutoriales guardados (funciona sin internet).
class TutorialsScreen extends StatelessWidget {
  const TutorialsScreen({super.key});

  Future<void> _create(BuildContext context, String topic) async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(content: Text('Creando tu tutorial...')));
    try {
      final t = await state.createTutorial(topic);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text('Listo, guardé "${t.title}".')));
    } on ApiException catch (e) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tutorials = state.tutorials;

    return HiloScaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              children: [
                const Align(alignment: Alignment.centerLeft, child: HiloLogo(size: 44)),
                const SizedBox(height: 10),
                Text(
                  tutorials.isEmpty
                      ? 'Todavía no tienes tutoriales guardados. Cuando Hilo te ayude con algo, puedes guardarlo aquí.'
                      : 'Estos son todos los Tutoriales que tienes ahora mismo guardados.',
                  style: const TextStyle(fontSize: 18, height: 1.35),
                ),
                const SizedBox(height: 20),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: tutorials.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.0,
                  ),
                  itemBuilder: (context, i) {
                    final t = tutorials[i];
                    return Material(
                      color: isDark ? HiloColors.cardDark : HiloColors.cardLight,
                      borderRadius: BorderRadius.circular(24),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => TutorialDetailScreen(tutorial: t)),
                        ),
                        child: Container(
                          alignment: Alignment.bottomRight,
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            t.title,
                            textAlign: TextAlign.right,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                const Text('Podemos generar uno nuevo cuando tú gustes.',
                    style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
          HiloInputBar(
            hint: 'Crear un tutorial...',
            showClip: true,
            onSubmit: (text) => _create(context, text),
          ),
        ],
      ),
    );
  }
}

class TutorialDetailScreen extends StatelessWidget {
  const TutorialDetailScreen({super.key, required this.tutorial});
  final Tutorial tutorial;

  Future<void> _confirmDelete(BuildContext context) async {
    final state = context.read<AppState>();
    final nav = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Borrar este tutorial?'),
        content: const Text('Ya no lo podrás leer en tu teléfono.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sí, borrar')),
        ],
      ),
    );
    if (ok == true) {
      await state.deleteTutorial(tutorial);
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tutorial'),
        actions: [
          IconButton(
            tooltip: 'Borrar',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(tutorial.title,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SimpleMarkdown(tutorial.content, fontSize: 18),
          ],
        ),
      ),
    );
  }
}
