import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

/// Opciones avanzadas (ocultas): reglas de guardado de tutoriales e IA local.
class AdvancedScreen extends StatelessWidget {
  const AdvancedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final shortToken = state.token.length > 12 ? '${state.token.substring(0, 12)}…' : state.token;
    return Scaffold(
      appBar: AppBar(title: const Text('Opciones avanzadas')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Preguntarme antes de guardar un tutorial',
                  style: TextStyle(fontSize: 18)),
              subtitle: const Text(
                  'Si lo apagas, Hilo guardará solo cada respuesta como tutorial.'),
              value: state.askBeforeSave,
              onChanged: state.setAskBeforeSave,
            ),
            const Divider(height: 32),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: false,
              title: Text('IA local (sin internet)', style: TextStyle(fontSize: 18)),
              subtitle: Text('Próximamente.'),
            ),
            const Divider(height: 32),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Llave de acceso de este teléfono', style: TextStyle(fontSize: 18)),
              subtitle: Text(shortToken),
            ),
          ],
        ),
      ),
    );
  }
}
