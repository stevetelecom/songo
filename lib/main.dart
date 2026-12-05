import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'features/home/presentation/shell_screen.dart';
import 'features/settings/application/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const SongoApp(),
    ),
  );
}

/// Application Songo.
class SongoApp extends StatelessWidget {
  const SongoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Songo',
      debugShowCheckedModeBanner: false,
      theme: construireTheme(),
      home: const ShellScreen(),
    );
  }
}
