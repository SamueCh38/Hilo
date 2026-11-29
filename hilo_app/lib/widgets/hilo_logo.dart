import 'package:flutter/material.dart';

class HiloLogo extends StatelessWidget {
  const HiloLogo({super.key, this.size = 100});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/logo.png', height: size, fit: BoxFit.contain);
  }
}
