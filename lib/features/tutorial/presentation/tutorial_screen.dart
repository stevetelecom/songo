import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/textes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Tutoriel interactif en 4 étapes, traduit.
class TutorialScreen extends ConsumerStatefulWidget {
  const TutorialScreen({super.key});

  @override
  ConsumerState<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends ConsumerState<TutorialScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  /// Étapes : icône, clé du titre, clé du texte.
  static const List<(IconData icone, Cle titre, Cle texte)> _etapes =
      <(IconData, Cle, Cle)>[
        (Icons.grid_view, Cle.plateauTitre, Cle.plateauTexte),
        (Icons.arrow_forward, Cle.semisTitre, Cle.semisTexte),
        (Icons.catching_pokemon, Cle.captureTitre, Cle.captureTexte),
        (Icons.emoji_events, Cle.victoireTitre, Cle.victoireTexte),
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
    final t = ref.watch(textesProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(t[Cle.tutorielTitre], style: styleTitre(32)),
            const SizedBox(height: 8),
            Text(
              t.format(Cle.etapeSur, {
                'etape': '${_page + 1}',
                'total': '${_etapes.length}',
              }),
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
                          Icon(e.$1, size: 72, color: AppColors.or),
                          const SizedBox(height: 20),
                          Text(
                            t[e.$2],
                            style: styleTitre(24),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            t[e.$3],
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
                    child: Text(t[Cle.precedent]),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _page < _etapes.length - 1 ? _suivant : null,
                    child: Text(t[Cle.suivant]),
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
                child: Text(t[Cle.recommencerTutoriel]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
