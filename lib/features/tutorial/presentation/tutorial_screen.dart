import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Tutoriel interactif en 4 étapes.
class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const List<_Etape> _etapes = <_Etape>[
    _Etape(
      titre: 'Le plateau',
      icone: Icons.grid_view,
      texte:
          'Le Songo se joue à deux sur un plateau de 14 cases, '
          '7 par joueur, chacune contenant 5 graines au départ. '
          'Chaque joueur possède un grenier pour ses captures.',
    ),
    _Etape(
      titre: 'Le semis',
      icone: Icons.arrow_forward,
      texte:
          'À son tour, le joueur vide une de ses cases non vides et '
          'sème les graines une par une, sans sauter de case. Dans son '
          'camp il avance de droite à gauche, dans le camp adverse de '
          'gauche à droite : S1 → … → S7 → N1 → … → N7 → S1.',
    ),
    _Etape(
      titre: 'La capture',
      icone: Icons.catching_pokemon,
      texte:
          'Si la dernière graine tombe dans une case adverse contenant '
          '2 à 4 graines, le joueur capture cette case et les cases '
          'adverses précédentes contenant 2 à 4 graines. La case 1 adverse '
          'n’est prise qu’en chaîne ou après un tour complet (1 graine).',
    ),
    _Etape(
      titre: 'La victoire',
      icone: Icons.emoji_events,
      texte:
          'La partie s’arrête à 40 graines capturées, s’il reste moins de '
          '10 graines sur le plateau, ou si la solidarité est impossible. '
          'Les graines restantes reviennent au propriétaire de leur camp ; '
          'sans joueur à 40, la partie est nulle.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _suivant() {
    if (_page < _etapes.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _precedent() {
    if (_page > 0) {
      _controller.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text('Tutoriel', style: styleTitre(32)),
            const SizedBox(height: 8),
            Text(
              'Étape ${_page + 1} sur ${_etapes.length}',
              style: const TextStyle(color: AppColors.discret),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: _etapes.length,
                itemBuilder: (context, index) {
                  final e = _etapes[index];
                  return Card(
                    color: AppColors.foret2,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(e.icone, size: 72, color: AppColors.or),
                          const SizedBox(height: 20),
                          Text(
                            e.titre,
                            style: styleTitre(24),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            e.texte,
                            style: const TextStyle(
                              color: AppColors.texte,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _page > 0 ? _precedent : null,
                    child: const Text('Précédent'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _page < _etapes.length - 1 ? _suivant : null,
                    child: const Text('Suivant'),
                  ),
                ),
              ],
            ),
            if (_page == _etapes.length - 1) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  _controller.animateToPage(
                    0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                child: const Text('Recommencer le tutoriel'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Etape {
  const _Etape({
    required this.titre,
    required this.icone,
    required this.texte,
  });

  final String titre;
  final IconData icone;
  final String texte;
}
