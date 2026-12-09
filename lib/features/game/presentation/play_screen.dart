import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/textes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../engine/songo_ai.dart';
import '../application/game_controller.dart';
import 'game_screen.dart';

/// Écran de préparation d'une partie, accessible par l'onglet « Jouer ».
class PlayScreen extends ConsumerWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(textesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t[Cle.jouer])),
      body: const SafeArea(child: PlayContent()),
    );
  }
}

/// Choix du mode et du niveau, puis lancement de la partie.
///
/// Réutilisé dans l'onglet « Jouer » de la navigation du bas.
class PlayContent extends ConsumerStatefulWidget {
  const PlayContent({super.key});

  @override
  ConsumerState<PlayContent> createState() => _PlayContentState();
}

class _PlayContentState extends ConsumerState<PlayContent> {
  Mode _mode = Mode.solo;
  Niveau _niveau = Niveau.moyen;

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(textesProvider);
    final ui = ref.watch(partieProvider);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.sports_esports, size: 56, color: AppColors.or),
            const SizedBox(height: 16),
            Text(
              t[Cle.modeDeJeu],
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            SegmentedButton<Mode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: Mode.solo,
                  label: Text(t[Cle.solo]),
                  icon: const Icon(Icons.smart_toy),
                ),
                ButtonSegment(
                  value: Mode.local,
                  label: Text(t[Cle.deuxJoueurs]),
                  icon: const Icon(Icons.group),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            if (_mode == Mode.solo) ...[
              const SizedBox(height: 20),
              Text(
                t[Cle.niveauIa],
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SegmentedButton<Niveau>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: Niveau.facile,
                    label: Text(t[Cle.facile]),
                  ),
                  ButtonSegment(value: Niveau.moyen, label: Text(t[Cle.moyen])),
                  ButtonSegment(
                    value: Niveau.difficile,
                    label: Text(t[Cle.difficile]),
                  ),
                ],
                selected: {_niveau},
                onSelectionChanged: (s) => setState(() => _niveau = s.first),
              ),
            ],
            const SizedBox(height: 36),
            // Reprise d'une partie laissée en pause depuis un autre onglet.
            if (ui.enCours) ...[
              FilledButton.icon(
                onPressed: () {
                  ref.read(partieProvider.notifier).reprendre();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const GameScreen()),
                  );
                },
                icon: const Icon(Icons.play_circle_outline),
                label: Text(t[Cle.continuerPartie]),
              ),
              const SizedBox(height: 10),
            ],
            FilledButton.tonalIcon(
              onPressed: () {
                ref.read(partieProvider.notifier).nouvelle(_mode, _niveau);
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const GameScreen()),
                );
              },
              icon: const Icon(Icons.play_arrow),
              label: Text(t[Cle.commencer]),
            ),
          ],
        ),
      ),
    );
  }
}
