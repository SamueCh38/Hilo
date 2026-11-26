import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HiloInputBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onSubmitted;
  final VoidCallback? onAttachTap;
  final bool isDark;

  const HiloInputBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onSubmitted,
    this.onAttachTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? HiloColors.darkInputFill : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HiloColors.accentBlue, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: HiloColors.accentBlue.withValues(alpha: isDark ? 0.25 : 0.14),
            blurRadius: 14,
            spreadRadius: 1,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Row(
        children: [
          IconButton(
            onPressed: onAttachTap ?? () {},
            icon: Transform.rotate(
              angle: -0.35,
              child: Icon(
                Icons.attach_file_rounded,
                color: isDark ? Colors.white70 : const Color(0xFF5A5A5A),
                size: 26,
              ),
            ),
            tooltip: 'Adjuntar',
          ),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (val) {
                if (val.trim().isNotEmpty) onSubmitted(val.trim());
              },
              style: TextStyle(
                fontSize: 18,
                color: isDark ? Colors.white : HiloColors.textDark,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  fontSize: 18,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.75)
                      : const Color(0xFFC8C8C8),
                ),
                border: InputBorder.none,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.send_rounded, color: HiloColors.accentBlue),
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  onSubmitted(controller.text.trim());
                }
              },
            ),
        ],
      ),
    );
  }
}
