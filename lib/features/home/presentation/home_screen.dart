import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/textes.dart';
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

/// Animation de fondu pour l'accueil.
class _FadeIn extends StatefulWidget {
  const _FadeIn({required this.child});
  final Widget child;

  @override
  State<_FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<_FadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}

class _HomeContentState extends ConsumerState<HomeContent> {
  Mode _mode = Mode.solo;
  Niveau _niveau = Niveau.moyen;

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(textesProvider);
    return _FadeIn(
      child: Center(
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
            Text(
              t[Cle.sousTitre],
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.discret),
            ),
            const SizedBox(height: 36),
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
                  ButtonSegment(
                    value: Niveau.moyen,
                    label: Text(t[Cle.moyen]),
                  ),
                  ButtonSegment(
                    value: Niveau.difficile,
                    label: Text(t[Cle.difficile]),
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
              label: Text(t[Cle.commencer]),
            ),
          ],
        ),
      ),
    ),
  );
  }
}
