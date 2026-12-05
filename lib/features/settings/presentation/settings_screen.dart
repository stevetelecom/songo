import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/textes.dart';
import '../../settings/application/settings_provider.dart';

/// Écran des réglages de l'application.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reglages = ref.watch(reglagesProvider);
    final t = ref.watch(textesProvider);
    final isSombre = reglages.themeSombre;
    return Scaffold(
      appBar: AppBar(
        title: Text(t[Cle.parametres]),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _SectionTitre(texte: t[Cle.sons]),
          SwitchListTile(
            title: Text(t[Cle.sons]),
            value: reglages.sons,
            onChanged: (v) => ref.read(reglagesProvider.notifier).setSons(v),
          ),
          _SectionTitre(texte: t[Cle.vibrations]),
          SwitchListTile(
            title: Text(t[Cle.vibrations]),
            value: reglages.vibrations,
            onChanged: (v) => ref.read(reglagesProvider.notifier).setVibrations(v),
          ),
          _SectionTitre(texte: t[Cle.langue]),
          DropdownButtonFormField<String>(
            initialValue: reglages.langue,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: const [
              DropdownMenuItem(value: 'fr', child: Text('Français')),
              DropdownMenuItem(value: 'en', child: Text('English')),
            ],
            onChanged: (v) => ref.read(reglagesProvider.notifier).setLangue(v!),
          ),
          _SectionTitre(texte: 'Thème'),
          SwitchListTile(
            title: const Text('Sombre'),
            value: isSombre,
            onChanged: (v) => ref.read(reglagesProvider.notifier).setThemeSombre(v),
            secondary: const Icon(Icons.dark_mode),
          ),
          _SectionTitre(texte: 'Notifications'),
          SwitchListTile(
            title: const Text('Activer les notifications'),
            value: reglages.notifications,
            onChanged: (v) => ref.read(reglagesProvider.notifier).setNotifications(v),
          ),
          _SectionTitre(texte: 'Basses'),
          SwitchListTile(
            title: const Text('Effets sonores renforcés en basses'),
            value: reglages.basse,
            onChanged: (v) => ref.read(reglagesProvider.notifier).setBasse(v),
          ),
        ],
      ),
    );
  }
}

class _SectionTitre extends StatelessWidget {
  const _SectionTitre({required this.texte});
  final String texte;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        texte,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }
}
