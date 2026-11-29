import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../services/api_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// TELÉFONO VIEJO: genera un código QR de un solo uso (vence en 10 minutos).
class SendTransferScreen extends StatefulWidget {
  const SendTransferScreen({super.key});

  @override
  State<SendTransferScreen> createState() => _SendTransferScreenState();
}

class _SendTransferScreenState extends State<SendTransferScreen> {
  String? _code;
  String? _error;
  bool _loading = false;

  Future<void> _generate() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final code = await context.read<AppState>().createTransferCode();
      if (mounted) setState(() => _code = code);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pasar a otro teléfono')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'En tu teléfono nuevo abre Hilo, elige "No, ya usaba Hilo en otro teléfono" y escanea este código.',
              style: TextStyle(fontSize: 18, height: 1.4),
            ),
            const SizedBox(height: 24),
            if (_code == null)
              FilledButton(
                onPressed: _loading ? null : _generate,
                child: Text(_loading ? 'Generando...' : 'Generar código QR'),
              )
            else ...[
              Center(
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(12),
                  child: QrImageView(data: _code!, size: 260),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: SelectableText(_code!,
                    style: const TextStyle(fontSize: 28, letterSpacing: 4, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              const Text(
                'Si no puedes escanear, escribe este código en el otro teléfono. Solo sirve una vez y vence en 10 minutos.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(fontSize: 17, color: Colors.redAccent)),
            ],
          ],
        ),
      ),
    );
  }
}

/// TELÉFONO NUEVO: escanea el QR (o escribe el código) y recibe tus datos.
class ReceiveTransferScreen extends StatefulWidget {
  const ReceiveTransferScreen({super.key});

  @override
  State<ReceiveTransferScreen> createState() => _ReceiveTransferScreenState();
}

class _ReceiveTransferScreenState extends State<ReceiveTransferScreen> {
  final _manual = TextEditingController();
  bool _processing = false;
  String? _error;

  @override
  void dispose() {
    _manual.dispose();
    super.dispose();
  }

  Future<void> _receive(String code) async {
    if (_processing) return;
    setState(() {
      _processing = true;
      _error = null;
    });
    final nav = Navigator.of(context);
    try {
      await context.read<AppState>().importFromCode(code);
      // El perfil ya quedó cargado: volvemos a la pantalla principal.
      nav.popUntil((r) => r.isFirst);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recibir mis datos')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'En tu teléfono anterior ve a Opciones → "Pasar mis datos a otro teléfono" y apunta la cámara al código QR.',
              style: TextStyle(fontSize: 18, height: 1.4),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 300,
                child: MobileScanner(
                  onDetect: (capture) {
                    final value = capture.barcodes.isEmpty ? null : capture.barcodes.first.rawValue;
                    if (value != null && value.isNotEmpty) _receive(value);
                  },
                  errorBuilder: (context, error, child) => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No pude abrir la cámara. Revisa el permiso o escribe el código abajo.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('¿No puedes escanear? Escribe el código:', style: TextStyle(fontSize: 17)),
            const SizedBox(height: 8),
            TextField(
              controller: _manual,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(fontSize: 22, letterSpacing: 3),
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'ABCD2345'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _processing ? null : () => _receive(_manual.text),
              child: Text(_processing ? 'Recibiendo...' : 'Recibir mis datos'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(_error!, style: const TextStyle(fontSize: 17, color: Colors.redAccent)),
            ],
            const SizedBox(height: 10),
            const Text('Bluetooth: próximamente.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: HiloColors.blue)),
          ],
        ),
      ),
    );
  }
}
