import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/notifications/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/home/presentation/shell_screen.dart';
import 'features/settings/application/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Polices lues uniquement dans les assets : aucune requête réseau.
  GoogleFonts.config.allowRuntimeFetching = false;
  // Notifications locales pour la fin de partie.
  await ServiceNotifications.initialiser();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const SongoApp(),
    ),
  );
}

/// Application Songo.
class SongoApp extends ConsumerWidget {
  const SongoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reglages = ref.watch(reglagesProvider);
    return MaterialApp(
      title: 'Songo',
      debugShowCheckedModeBanner: false,
      theme: construireTheme(sombre: reglages.themeSombre),
      home: const ShellScreen(),
    );
  }
}