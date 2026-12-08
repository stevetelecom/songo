import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/textes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../game/presentation/play_screen.dart';

/// Accueil : présentation du jeu et accès rapide à l'onglet « Jouer ».
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SafeArea(child: HomeContent()));
  }
}

/// Contenu de l'accueil, réutilisé dans le shell de navigation.
class HomeContent extends ConsumerStatefulWidget {
  const HomeContent({super.key, this.onJouer});

  /// Ouvre l'onglet « Jouer » de la navigation du bas.
  final VoidCallback? onJouer;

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
              Text('Songo', style: styleTitre(54), textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(
                t[Cle.sousTitre],
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.discret),
              ),
              const SizedBox(height: 36),
              FilledButton.icon(
                onPressed:
                    widget.onJouer ??
                    () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PlayScreen(),
                      ),
                    ),
                icon: const Icon(Icons.sports_esports),
                label: Text(t[Cle.jouer]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
