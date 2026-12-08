import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/textes.dart';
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
  late final TextEditingController _nomSecondController;
  ErreurNom? _erreurNom;
  ErreurNom? _erreurSecond;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: ref.read(nomJoueurProvider));
    _nomSecondController = TextEditingController(
      text: ref.read(nomAdversaireProvider),
    );
  }

  @override
  void dispose() {
    _nomController.dispose();
    _nomSecondController.dispose();
    super.dispose();
  }

  /// Message traduit correspondant à une erreur de saisie.
  String _messageErreur(ErreurNom erreur, Textes t) => switch (erreur) {
    ErreurNom.vide => t[Cle.nomObligatoire],
    ErreurNom.tropLong => t[Cle.nomMax20],
    ErreurNom.caracteres => t[Cle.nomCaracteres],
  };

  /// Enregistre les deux noms : le joueur local et le second joueur.
  /// Le second nom est facultatif (vide = nom par défaut du plateau).
  Future<void> _enregistrerNom() async {
    final erreur = ValidationEntree.validerNomJoueur(_nomController.text);
    final second = _nomSecondController.text.trim();
    final erreurSecond = second.isEmpty
        ? null
        : ValidationEntree.validerNomJoueur(second);
    setState(() {
      _erreurNom = erreur;
      _erreurSecond = erreurSecond;
    });
    if (erreur != null || erreurSecond != null) {
      return;
    }
    await ref
        .read(nomJoueurProvider.notifier)
        .definir(ValidationEntree.nettoyer(_nomController.text));
    await ref.read(nomAdversaireProvider.notifier).definir(second);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ref.read(textesProvider)[Cle.nomEnregistre])),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(textesProvider);
    final stats = ref.watch(statistiquesProvider);
    final reglages = ref.watch(reglagesProvider);
    final erreur = _erreurNom;
    final erreurSecond = _erreurSecond;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(t[Cle.profil], style: styleTitre(32)),
          const SizedBox(height: 16),
          Card(
            color: AppColors.foret2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t[Cle.nomDuJoueur],
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nomController,
                    maxLength: 20,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: t[Cle.tonPrenom],
                      errorText: erreur == null
                          ? null
                          : _messageErreur(erreur, t),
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
                  const SizedBox(height: 16),
                  Text(
                    t[Cle.nomSecond],
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nomSecondController,
                    maxLength: 20,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: t[Cle.nomSecond],
                      errorText: erreurSecond == null
                          ? null
                          : _messageErreur(erreurSecond, t),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (v) {
                      final filtre = ValidationEntree.filtrerNomJoueur(v);
                      if (filtre != v) {
                        _nomSecondController.value = TextEditingValue(
                          text: filtre,
                          selection: TextSelection.collapsed(
                            offset: filtre.length,
                          ),
                        );
                      }
                      setState(() => _erreurSecond = null);
                    },
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _enregistrerNom,
                    child: Text(t[Cle.enregistrer]),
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
                  Text(
                    t[Cle.statistiques],
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  _LigneStat(
                    libelle: t[Cle.partiesJouees],
                    valeur: '${stats.partiesJouees}',
                  ),
                  _LigneStat(
                    libelle: t[Cle.victoires],
                    valeur: '${stats.victoires}',
                  ),
                  _LigneStat(
                    libelle: t[Cle.grainesCapturees],
                    valeur: '${stats.grainesCapturees}',
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () async {
                      await ref
                          .read(statistiquesProvider.notifier)
                          .reinitialiser();
                    },
                    child: Text(t[Cle.reinitialiserStats]),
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
                  Text(
                    t[Cle.parametres],
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  SwitchListTile(
                    title: Text(t[Cle.sons]),
                    value: reglages.sons,
                    onChanged: (v) =>
                        ref.read(reglagesProvider.notifier).setSons(v),
                  ),
                  SwitchListTile(
                    title: Text(t[Cle.vibrations]),
                    value: reglages.vibrations,
                    onChanged: (v) =>
                        ref.read(reglagesProvider.notifier).setVibrations(v),
                  ),
                  ListTile(
                    title: Text(t[Cle.langue]),
                    trailing: DropdownButton<String>(
                      value: reglages.langue,
                      items: [
                        DropdownMenuItem(
                          value: 'fr',
                          child: Text(t[Cle.francais]),
                        ),
                        DropdownMenuItem(
                          value: 'en',
                          child: Text(t[Cle.anglais]),
                        ),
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
