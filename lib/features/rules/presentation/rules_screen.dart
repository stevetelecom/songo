import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Page des règles, disponible hors-ligne.
class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  static const List<_Section> _sections = <_Section>[
    _Section(
      titre: 'Matériel et plateau',
      contenu:
          'Deux joueurs, NORD et SUD. Chacun possède un camp de 7 cases, '
          'avec 5 graines par case au départ, soit 70 graines au total. '
          'Chaque joueur a un grenier pour ses captures. Face à son camp, '
          'sa case 7 est à sa gauche et sa case 1 à sa droite.',
    ),
    _Section(
      titre: 'Déroulement d’un tour',
      contenu:
          'Le joueur choisit une case non vide de son camp, ramasse toutes '
          'ses graines et les dépose une à une, sans sauter de case. Dans '
          'son camp il avance de droite à gauche ; dans le camp adverse de '
          'gauche à droite. Circuit : S1 → S2 → … → S7 → N1 → … → N7 → S1.',
    ),
    _Section(
      titre: 'Grande case (14 graines ou plus)',
      contenu:
          'Le joueur fait un tour complet du plateau (13 graines) sans '
          'remplir sa case de départ, puis distribue le reste uniquement '
          'dans le camp adverse à partir de sa case 1, en bouclant si '
          'nécessaire.',
    ),
    _Section(
      titre: 'Prises',
      contenu:
          'Si la dernière graine tombe dans une case adverse (sauf la case '
          '1) contenant 2 à 4 graines après dépôt, le joueur récolte cette '
          'case, puis les cases précédentes du camp adverse contenant 2 à 4 '
          'graines. Arrivée sur la case 1 adverse : aucune prise après un '
          'semis simple ; après un tour complet, seule la dernière graine '
          'est récoltée. La case 1 peut être prise dans une chaîne.',
    ),
    _Section(
      titre: 'Solidarité',
      contenu:
          'Quand toutes les cases de l’adversaire sont vides, le joueur doit '
          'lui apporter au moins 7 graines en un coup. Si c’est impossible, '
          'il joue le coup qui en apporte le maximum. Si aucun coup '
          'n’atteint le camp adverse, la partie s’arrête.',
    ),
    _Section(
      titre: 'Interdits',
      contenu:
          'Une capture qui viderait complètement le camp adverse est '
          'annulée. Il est interdit de semer 1 ou 2 graines chez '
          'l’adversaire depuis sa case 7 ; si le joueur y est contraint, ces '
          'graines reviennent à l’adversaire. Une case 7 à 3 graines ou plus '
          'est libre.',
    ),
    _Section(
      titre: 'Fin de partie et résultat',
      contenu:
          'La partie s’arrête dès qu’un joueur atteint 40 graines. Elle '
          's’arrête aussi s’il reste moins de 10 graines sur le plateau ou si '
          'la solidarité est impossible : les graines restantes reviennent '
          'alors au propriétaire de leur camp. Aucun joueur ne dépassant 39 '
          'graines, la partie est nulle (par exemple 38 à 32).',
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
