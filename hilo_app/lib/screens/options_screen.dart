import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/profile.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/hilo_logo.dart';
import '../widgets/hilo_scaffold.dart';
import '../widgets/input_bar.dart';

/// Pantalla 8: Opciones y perfil (¿Quién soy? / Lo que prefiero / Lo importante).
class OptionsScreen extends StatelessWidget {
  const OptionsScreen({super.key});

  Future<void> _changeWithAi(BuildContext context, String text) async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await state.updateProfileWithAi(text);
      messenger.showSnackBar(const SnackBar(content: Text('Listo, ya cambié tu información.')));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final p = state.profile ?? const Profile();

    return HiloScaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              children: [
                // Mantener presionado el logo abre las Opciones avanzadas (ocultas).
                GestureDetector(
                  onLongPress: () => Navigator.of(context).pushNamed('/advanced'),
                  child: const Align(alignment: Alignment.centerLeft, child: HiloLogo(size: 44)),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Esta es la información que puedo cambiar, puedes presionarla o pedirme que la cambie.',
                  style: TextStyle(fontSize: 18, height: 1.35),
                ),
                const SizedBox(height: 18),
                _InfoBlock(
                  icon: Icons.person_outline,
                  title: '¿Quién soy?',
                  text: p.quienSoy,
                  onTap: () => _edit(context, 0),
                ),
                _InfoBlock(
                  icon: Icons.check_circle_outline,
                  title: 'Lo que prefiero',
                  text: p.preferenciasTexto,
                  onTap: () => _edit(context, 1),
                ),
                _InfoBlock(
                  icon: Icons.error_outline,
                  title: 'Lo importante',
                  text: p.importanteTexto,
                  onTap: () => _edit(context, 2),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Solo dime si quieres que cambie algún dato y con gusto puedo hacerlo.',
                  style: TextStyle(fontSize: 18, height: 1.35),
                ),
                const Divider(height: 40),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Modo oscuro', style: TextStyle(fontSize: 18)),
                  value: state.isDark,
                  onChanged: state.setDark,
                ),
                const SizedBox(height: 6),
                const Text('Tamaño de la letra', style: TextStyle(fontSize: 18)),
                Row(
                  children: [
                    const Text('A', style: TextStyle(fontSize: 14)),
                    Expanded(
                      child: Slider(
                        value: state.fontScale,
                        min: 0.9,
                        max: 1.6,
                        divisions: 7,
                        onChanged: state.setFontScale,
                      ),
                    ),
                    const Text('A', style: TextStyle(fontSize: 26)),
                  ],
                ),
                const SizedBox(height: 6),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.qr_code_2, size: 40, color: HiloColors.blue),
                  title: const Text('Pasar mis datos a otro teléfono',
                      style: TextStyle(fontSize: 18)),
                  onTap: () => Navigator.of(context).pushNamed('/transfer'),
                ),
              ],
            ),
          ),
          HiloInputBar(
            hint: 'Cambiar información...',
            showClip: false,
            onSubmit: (t) => _changeWithAi(context, t),
          ),
        ],
      ),
    );
  }

  /// Edición manual (sirve también sin internet).
  Future<void> _edit(BuildContext context, int block) async {
    final state = context.read<AppState>();
    final p = state.profile ?? const Profile();

    final fields = <String, TextEditingController>{};
    switch (block) {
      case 0:
        fields['Nombre'] = TextEditingController(text: p.nombre);
        fields['Edad'] = TextEditingController(text: p.edad?.toString() ?? '');
        fields['Ciudad o zona donde vives'] = TextEditingController(text: p.ubicacion);
        fields['Otros datos (ej. soy pensionado)'] = TextEditingController(text: p.datosExtra);
      case 1:
        fields['Cómo quieres que te explique'] = TextEditingController(text: p.preferencias);
        fields['Forma de trato (tú o usted)'] = TextEditingController(text: p.trato);
        fields['Último grado de estudios'] = TextEditingController(text: p.escolaridad);
      default:
        fields['Lo que Hilo debe recordar'] = TextEditingController(text: p.importante);
    }

    final names = fields.keys.toList();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(['¿Quién soy?', 'Lo que prefiero', 'Lo importante'][block]),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final n in names)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextField(
                    controller: fields[n],
                    keyboardType: n == 'Edad' ? TextInputType.number : TextInputType.multiline,
                    maxLines: block == 2 ? 5 : null,
                    minLines: 1,
                    decoration: InputDecoration(labelText: n, border: const OutlineInputBorder()),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(110, 46)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (ok == true) {
      String v(int i) => fields[names[i]]!.text.trim();
      switch (block) {
        case 0:
          await state.saveProfile(p.copyWith(
            nombre: v(0),
            edad: int.tryParse(v(1)),
            ubicacion: v(2),
            datosExtra: v(3),
          ));
        case 1:
          final trato = v(1).toLowerCase().contains('usted') ? 'usted' : 'tú';
          await state.saveProfile(p.copyWith(preferencias: v(0), trato: trato, escolaridad: v(2)));
        default:
          await state.saveProfile(p.copyWith(importante: v(0)));
      }
    }
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.icon, required this.title, required this.text, required this.onTap});
  final IconData icon;
  final String title;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 72),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(text, style: const TextStyle(fontSize: 15, height: 1.3)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
