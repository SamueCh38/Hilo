import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/advanced_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/options_screen.dart';
import 'screens/transfer_screen.dart';
import 'screens/tutorials_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: const HiloApp(),
    ),
  );
}

class HiloApp extends StatelessWidget {
  const HiloApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp(
      title: 'Hilo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: state.isDark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(state.fontScale)),
          child: child!,
        );
      },
      home: const _Root(),
      routes: {
        '/tutorials': (_) => const TutorialsScreen(),
        '/options': (_) => const OptionsScreen(),
        '/advanced': (_) => const AdvancedScreen(),
        '/transfer': (_) => const SendTransferScreen(),
      },
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (!state.ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return state.profile == null ? const OnboardingScreen() : const HomeScreen();
  }
}
