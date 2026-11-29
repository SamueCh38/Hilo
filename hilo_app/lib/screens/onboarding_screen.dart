import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/profile.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/hilo_logo.dart';
import 'transfer_screen.dart';

/// Primera apertura: "¿Es la primera vez que trabajamos juntos?"
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _showForm = false;

  final _nombre = TextEditingController();
  final _edad = TextEditingController();
  final _ubicacion = TextEditingController();
  String _trato = 'tú';
  String _escolaridad = 'Primaria';

  static const _niveles = [
    'Sin estudios',
    'Primaria',
    'Secundaria',
    'Preparatoria',
    'Licenciatura',
    'Posgrado',
  ];

  @override
  void dispose() {
    _nombre.dispose();
    _edad.dispose();
    _ubicacion.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<AppState>().saveProfile(Profile(
          nombre: _nombre.text.trim(),
          edad: int.tryParse(_edad.text.trim()),
          escolaridad: _escolaridad,
          ubicacion: _ubicacion.text.trim(),
          trato: _trato,
        ));
    // Al guardar el perfil, la app cambia sola a la pantalla principal.
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: _showForm ? _form(isDark) : _question(isDark),
            ),
          ),
        ),
      ),
    );
  }

  Widget _question(bool isDark) {
    return Column(
      children: [
        const HiloLogo(size: 120),
        const SizedBox(height: 24),
        Text('HILO',
            style: TextStyle(
                fontSize: 30,
                letterSpacing: 2,
                color: isDark ? Colors.white : HiloColors.navy)),
        const SizedBox(height: 32),
        const Text('¡Hola! Soy Hilo, tu asistente personal.\n\n¿Es la primera vez que trabajamos juntos?',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 22, height: 1.35)),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => setState(() => _showForm = true),
            child: const Text('Sí, es la primera vez'),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 56),
              side: const BorderSide(color: HiloColors.blue, width: 2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ReceiveTransferScreen()),
            ),
            child: Text('No, ya usaba Hilo en otro teléfono',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, color: isDark ? Colors.white : HiloColors.navy)),
          ),
        ),
      ],
    );
  }

  Widget _form(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Cuéntame un poco de ti',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Así sabré cómo explicarte las cosas de forma clara. Todo se queda en tu teléfono.',
            style: TextStyle(fontSize: 16, height: 1.35)),
        const SizedBox(height: 22),
        const Text('¿Cómo prefieres que te trate?', style: TextStyle(fontSize: 18)),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'tú', label: Text('De tú', style: TextStyle(fontSize: 17))),
            ButtonSegment(value: 'usted', label: Text('De usted', style: TextStyle(fontSize: 17))),
          ],
          selected: {_trato},
          onSelectionChanged: (s) => setState(() => _trato = s.first),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _nombre,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(fontSize: 18),
          decoration: const InputDecoration(labelText: '¿Cómo te llamas?', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _edad,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontSize: 18),
          decoration: const InputDecoration(labelText: '¿Cuántos años tienes?', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: _escolaridad,
          decoration: const InputDecoration(labelText: 'Último grado de estudios', border: OutlineInputBorder()),
          items: [for (final n in _niveles) DropdownMenuItem(value: n, child: Text(n, style: const TextStyle(fontSize: 18)))],
          onChanged: (v) => setState(() => _escolaridad = v ?? _escolaridad),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _ubicacion,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(fontSize: 18),
          decoration: const InputDecoration(
            labelText: '¿Dónde vives? (ej. CDMX, Oaxaca)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 26),
        SizedBox(
          width: double.infinity,
          child: FilledButton(onPressed: _finish, child: const Text('Empezar')),
        ),
        TextButton(
          onPressed: () => setState(() => _showForm = false),
          child: const Text('Regresar', style: TextStyle(fontSize: 17)),
        ),
      ],
    );
  }
}
