import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Barra redondeada con borde azul brillante (diseño de las pantallas 1 a 8).
class HiloInputBar extends StatefulWidget {
  const HiloInputBar({
    super.key,
    required this.hint,
    required this.onSubmit,
    this.enabled = true,
    this.showClip = true,
  });

  final String hint;
  final Future<void> Function(String text) onSubmit;
  final bool enabled;
  final bool showClip;

  @override
  State<HiloInputBar> createState() => _HiloInputBarState();
}

class _HiloInputBarState extends State<HiloInputBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.enabled) return;
    _controller.clear();
    await widget.onSubmit(text);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      constraints: const BoxConstraints(minHeight: 58),
      decoration: BoxDecoration(
        color: isDark ? Colors.transparent : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: HiloColors.blue, width: 2),
        boxShadow: [
          BoxShadow(color: HiloColors.blue.withValues(alpha: 0.35), blurRadius: 14),
        ],
      ),
      child: Row(
        children: [
          if (widget.showClip)
            IconButton(
              iconSize: 28,
              tooltip: 'Adjuntar archivo',
              icon: Icon(Icons.attach_file,
                  color: isDark ? Colors.white70 : Colors.black54),
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Adjuntar archivos estará disponible pronto.')),
              ),
            )
          else
            const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: widget.enabled,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submit(),
              style: TextStyle(
                  fontSize: 18, color: isDark ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: TextStyle(
                    fontSize: 18, color: isDark ? Colors.white54 : Colors.black38),
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            iconSize: 28,
            tooltip: 'Enviar',
            icon: const Icon(Icons.arrow_upward_rounded, color: HiloColors.blue),
            onPressed: widget.enabled ? _submit : null,
          ),
        ],
      ),
    );
  }
}
