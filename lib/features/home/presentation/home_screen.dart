import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../engine/songo_ai.dart';
import '../../game/application/game_controller.dart';
import '../../game/presentation/game_screen.dart';

/// Accueil : choix du mode et du niveau, puis lancement de la partie.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SafeArea(child: HomeContent()));
  }
}

/// Contenu de l'accueil, réutilisé dans le shell de navigation.
class HomeContent extends ConsumerStatefulWidget {
  const HomeContent({super.key});

  @override
  ConsumerState<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends ConsumerState<HomeContent> {
  Mode _mode = Mode.solo;
  Niveau _niveau = Niveau.moyen;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            const Icon(Icons.grain, size: 72, color: AppColors.or),
            const SizedBox(height: 12),
            Text(
              'Songo',
              style: styleTitre(54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            const Text(
              'Le jeu des graines, dans ta poche',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.discret),
            ),
            const SizedBox(height: 36),
            const Text(
              'Mode de jeu',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            SegmentedButton<Mode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: Mode.solo,
                  label: Text('Solo'),
                  icon: Icon(Icons.smart_toy),
                ),
                ButtonSegment(
                  value: Mode.local,
                  label: Text('Deux joueurs'),
                  icon: Icon(Icons.group),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            if (_mode == Mode.solo) ...[
              const SizedBox(height: 20),
              const Text(
                'Niveau de l’IA',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SegmentedButton<Niveau>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: Niveau.facile,
                    label: Text('Facile'),
                  ),
                  ButtonSegment(value: Niveau.moyen, label: Text('Moyen')),
                  ButtonSegment(
                    value: Niveau.difficile,
                    label: Text('Difficile'),
                  ),
                ],
                selected: {_niveau},
                onSelectionChanged: (s) =>
                    setState(() => _niveau = s.first),
              ),
            ],
            const SizedBox(height: 36),
            FilledButton.icon(
              onPressed: () {
                ref.read(partieProvider.notifier).nouvelle(_mode, _niveau);
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const GameScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Commencer la partie'),
            ),
          ],
        ),
      ),
    );
  }
}
