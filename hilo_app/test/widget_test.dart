import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hilo_app/screens/onboarding_screen.dart';

void main() {
  testWidgets('muestra el onboarding y permite abrir el formulario', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));

    expect(find.textContaining('¿Es la primera vez que trabajamos juntos?'), findsOneWidget);
    await tester.tap(find.text('Sí, es la primera vez'));
    await tester.pumpAndSettle();

    expect(find.text('Cuéntame un poco de ti'), findsOneWidget);
  });
}
