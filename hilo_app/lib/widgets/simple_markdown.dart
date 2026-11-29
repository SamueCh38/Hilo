import 'package:flutter/material.dart';

/// Muestra texto con listas ("1." y "-") y **negritas**, sin librerías externas.
class SimpleMarkdown extends StatelessWidget {
  const SimpleMarkdown(this.text, {super.key, this.fontSize = 17});
  final String text;
  final double fontSize;

  static final _bullet = RegExp(r'^[-*•]\s+(.*)$');
  static final _numbered = RegExp(r'^(\d+)[.)]\s+(.*)$');
  static final _bold = RegExp(r'\*\*(.+?)\*\*');

  TextSpan _spans(String line, TextStyle base) {
    final children = <TextSpan>[];
    var last = 0;
    for (final m in _bold.allMatches(line)) {
      if (m.start > last) children.add(TextSpan(text: line.substring(last, m.start)));
      children.add(TextSpan(
          text: m.group(1), style: const TextStyle(fontWeight: FontWeight.bold)));
      last = m.end;
    }
    if (last < line.length) children.add(TextSpan(text: line.substring(last)));
    return TextSpan(style: base, children: children);
  }

  @override
  Widget build(BuildContext context) {
    final base = (Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
        .copyWith(fontSize: fontSize, height: 1.4);
    final widgets = <Widget>[];

    for (final raw in text.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) {
        widgets.add(const SizedBox(height: 8));
        continue;
      }
      final b = _bullet.firstMatch(line);
      final n = _numbered.firstMatch(line);
      if (b != null || n != null) {
        final marker = b != null ? '•' : '${n!.group(1)}.';
        final content = b != null ? b.group(1)! : n!.group(2)!;
        widgets.add(Padding(
          padding: const EdgeInsets.only(left: 6, top: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 28, child: Text(marker, style: base)),
              Expanded(child: Text.rich(_spans(content, base))),
            ],
          ),
        ));
      } else {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text.rich(_spans(line, base)),
        ));
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: widgets);
  }
}
