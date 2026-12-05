import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Page des règles, disponible hors-ligne.
class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  static const List<_Section> _sections = <_Section>[
    _Section(
      titre: 'Matériel',
      contenu:
          'Plateau de 14 cases (7 par joueur), 5 graines par case, '
          '70 graines au total. Un grenier par joueur pour les captures.',
    ),
    _Section(
      titre: 'Déroulement d’un tour',
      contenu:
          'Les joueurs jouent à tour de rôle. Le joueur vide une de ses '
          'cases non vides et sème les graines une par une, sans sauter '
          'de case, dans le sens horaire, en bouclant sur les 14 cases.',
    ),
    _Section(
      titre: 'Grand semis (plus de 13 graines)',
      contenu:
          'La case de départ est sautée et la distribution continue '
          'exclusivement dans le camp adverse jusqu’à épuisement.',
    ),
    _Section(
      titre: 'Capture',
      contenu:
          'La dernière graine tombe dans une case adverse contenant 2 à 4 '
          'graines après dépôt : capture. La capture se poursuit en chaîne '
          'sur les cases adverses précédentes contenant 2 à 4 graines. '
          'Pas de capture si la dernière graine tombe dans la première '
          'case adverse.',
    ),
    _Section(
      titre: 'Interdits et obligations',
      contenu:
          'Une capture qui viderait tout le camp adverse est annulée. '
          'Si l’adversaire n’a plus de graines, le joueur doit lui en '
          'apporter. Il est interdit de semer 1 ou 2 graines chez '
          'l’adversaire depuis la case 7, sauf coup unique possible.',
    ),
    _Section(
      titre: 'Fin de partie',
      contenu:
          'La partie s’arrête à 40 graines capturées ou si un joueur ne '
          'peut plus jouer. Les graines restantes vont au joueur qui a '
          'joué en dernier. Le plus gros total gagne ; égalité : match nul.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Règles du Songo', style: styleTitre(32)),
          const SizedBox(height: 8),
          const Text(
            'Règles de référence du projet, disponibles hors-ligne.',
            style: TextStyle(color: AppColors.discret),
          ),
          const SizedBox(height: 16),
          for (final s in _sections) ...[
            Card(
              color: AppColors.foret2,
              child: ExpansionTile(
                title: Text(
                  s.titre,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(
                      s.contenu,
                      style: const TextStyle(height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _Section {
  const _Section({required this.titre, required this.contenu});

  final String titre;
  final String contenu;
}
