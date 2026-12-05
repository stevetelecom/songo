import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validation.dart';
import '../../settings/application/settings_provider.dart';
import '../application/profile_provider.dart';

/// Écran regroupant le profil joueur, les statistiques et les paramètres.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _nomController;
  String? _erreurNom;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(
      text: ref.read(nomJoueurProvider),
    );
  }

  @override
  void dispose() {
    _nomController.dispose();
    super.dispose();
  }

  Future<void> _enregistrerNom() async {
    final erreur = ValidationEntree.validerNomJoueur(_nomController.text);
    setState(() => _erreurNom = erreur);
    if (erreur != null) {
      return;
    }
    await ref
        .read(nomJoueurProvider.notifier)
        .definir(ValidationEntree.nettoyer(_nomController.text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nom enregistré')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(statistiquesProvider);
    final reglages = ref.watch(reglagesProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Profil', style: styleTitre(32)),
          const SizedBox(height: 16),
          Card(
            color: AppColors.foret2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nom du joueur',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nomController,
                    maxLength: 20,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: 'Ton prénom',
                      errorText: _erreurNom,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (v) {
                      final filtre = ValidationEntree.filtrerNomJoueur(v);
                      if (filtre != v) {
                        _nomController.value = TextEditingValue(
                          text: filtre,
                          selection: TextSelection.collapsed(
                            offset: filtre.length,
                          ),
                        );
                      }
                      setState(() => _erreurNom = null);
                    },
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _enregistrerNom,
                    child: const Text('Enregistrer'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: AppColors.foret2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Statistiques',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  _LigneStat(
                    libelle: 'Parties jouées',
                    valeur: '${stats.partiesJouees}',
                  ),
                  _LigneStat(
                    libelle: 'Victoires',
                    valeur: '${stats.victoires}',
                  ),
                  _LigneStat(
                    libelle: 'Graines capturées',
                    valeur: '${stats.grainesCapturees}',
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () async {
                      await ref
                          .read(statistiquesProvider.notifier)
                          .reinitialiser();
                    },
                    child: const Text('Réinitialiser les statistiques'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: AppColors.foret2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Paramètres',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  SwitchListTile(
                    title: const Text('Sons'),
                    value: reglages.sons,
                    onChanged: (v) =>
                        ref.read(reglagesProvider.notifier).setSons(v),
                  ),
                  SwitchListTile(
                    title: const Text('Vibrations'),
                    value: reglages.vibrations,
                    onChanged: (v) =>
                        ref.read(reglagesProvider.notifier).setVibrations(v),
                  ),
                  ListTile(
                    title: const Text('Langue'),
                    trailing: DropdownButton<String>(
                      value: reglages.langue,
                      items: const [
                        DropdownMenuItem(value: 'fr', child: Text('Français')),
                        DropdownMenuItem(value: 'en', child: Text('English')),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          ref.read(reglagesProvider.notifier).setLangue(v);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LigneStat extends StatelessWidget {
  const _LigneStat({required this.libelle, required this.valeur});

  final String libelle;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(libelle)),
          Text(valeur, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
