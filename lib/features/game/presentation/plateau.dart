import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/textes.dart';
import '../../../core/theme/app_colors.dart';
import '../application/game_controller.dart';

/// Plateau de Songo : camp Nord en haut, camp Sud en bas.
/// Rangée du haut (gauche à droite) : cases 7 à 13.
/// Rangée du bas (gauche à droite) : cases 6 à 0.
class Plateau extends ConsumerWidget {
  const Plateau({super.key, required this.ui, required this.onTap});

  final PartieUi ui;
  final void Function(int index) onTap;

  static const List<int> _haut = [7, 8, 9, 10, 11, 12, 13];
  static const List<int> _bas = [6, 5, 4, 3, 2, 1, 0];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(textesProvider);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.bois, AppColors.bois2],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          _rangee(_haut, t),
          const SizedBox(height: 8),
          _rangee(_bas, t),
        ],
      ),
    );
  }

  Widget _rangee(List<int> indices, Textes t) {
    final jouables = ui.jouables;
    return Row(
      children: [
        for (final i in indices)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: CasePlateau(
                key: Key('case-$i'),
                index: i,
                libelle: t.format(Cle.caseGraines, {
                  'case': '${i + 1}',
                  'graines': '${ui.affichage[i]}',
                }),
                graines: ui.affichage[i],
                jouable: jouables.contains(i),
                active: ui.caseActive == i,
                capturee: ui.captures.contains(i),
                onTap: () => onTap(i),
              ),
            ),
          ),
      ],
    );
  }
}

/// Une case du plateau : creux sombre, niveau de remplissage doré et compteur.
class CasePlateau extends StatelessWidget {
  const CasePlateau({
    super.key,
    required this.index,
    required this.libelle,
    required this.graines,
    required this.jouable,
    required this.active,
    required this.capturee,
    required this.onTap,
  });

  final int index;

  /// Libellé d'accessibilité traduit.
  final String libelle;
  final int graines;
  final bool jouable;
  final bool active;
  final bool capturee;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final remplissage = (graines / 20).clamp(0.0, 1.0);
    final Color bordure = capturee
        ? AppColors.terre
        : (jouable ? AppColors.or : Colors.transparent);

    return Semantics(
      button: jouable,
      label: libelle,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: active ? 1.18 : 1.0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: AspectRatio(
            aspectRatio: 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: bordure, width: active ? 3.0 : 2.5),
                gradient: const RadialGradient(
                  center: Alignment(0, -0.3),
                  colors: [Color(0xFF2B170A), Color(0xFF1A0D05)],
                ),
                boxShadow: [
                  if (capturee)
                    BoxShadow(
                      color: AppColors.terre.withValues(alpha: 0.8),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  if (active)
                    BoxShadow(
                      color: AppColors.or.withValues(alpha: 0.6),
                      blurRadius: 18,
                      spreadRadius: 1,
                    ),
                ],
              ),
              child: ClipOval(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        widthFactor: 1,
                        heightFactor: remplissage,
                        child: Container(
                          color: AppColors.or.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Text(
                        '$graines',
                        key: ValueKey<int>(graines),
                        style: const TextStyle(
                          color: AppColors.creme,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
