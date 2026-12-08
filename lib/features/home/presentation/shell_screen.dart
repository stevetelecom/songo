import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/textes.dart';
import '../../game/presentation/play_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../rules/presentation/rules_screen.dart';
import '../../tutorial/presentation/tutorial_screen.dart';
import '../presentation/home_screen.dart';

/// Coquille principale de l'application avec navigation par barre du bas.
class ShellScreen extends ConsumerStatefulWidget {
  const ShellScreen({super.key});

  @override
  ConsumerState<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends ConsumerState<ShellScreen> {
  int _index = 0;

  /// Index de l'onglet « Jouer », cible du bouton de l'accueil.
  static const int _indexJouer = 1;

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(textesProvider);
    final pages = <Widget>[
      HomeContent(onJouer: () => setState(() => _index = _indexJouer)),
      const PlayContent(),
      const TutorialScreen(),
      const RulesScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: t[Cle.accueil],
          ),
          NavigationDestination(
            icon: const Icon(Icons.sports_esports_outlined),
            selectedIcon: const Icon(Icons.sports_esports),
            label: t[Cle.jouer],
          ),
          NavigationDestination(
            icon: const Icon(Icons.school_outlined),
            selectedIcon: const Icon(Icons.school),
            label: t[Cle.tutoriel],
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: t[Cle.regles],
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: t[Cle.profil],
          ),
        ],
      ),
    );
  }
}
