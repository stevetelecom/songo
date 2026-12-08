import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/textes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/graines_3d.dart';
import '../application/game_controller.dart';

/// Plateau de Songo : camp Nord en haut, camp Sud en bas.
/// Rangée du haut (gauche à droite) : cases 7 à 13.
/// Rangée du bas (gauche à droite) : cases 6 à 0.
///
/// Le plateau occupe toute la largeur disponible et prend une légère
/// inclinaison en perspective pour renforcer l'effet de volume.
class Plateau extends ConsumerWidget {
  const Plateau({super.key, required this.ui, required this.onTap});

  final PartieUi ui;
  final void Function(int index) onTap;

  static const List<int> _haut = [7, 8, 9, 10, 11, 12, 13];
  static const List<int> _bas = [6, 5, 4, 3, 2, 1, 0];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(textesProvider);
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0012)
        ..rotateX(0.035),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.bois, AppColors.bois2],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 30,
              offset: const Offset(0, 16),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          children: [
            _rangee(_haut, t),
            const SizedBox(height: 10),
            _rangee(_bas, t),
          ],
        ),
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
              padding: const EdgeInsets.symmetric(horizontal: 4),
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

/// Une case du plateau : creux sombre en volume, graines 3D et compteur.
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
    final Color bordure = capturee
        ? AppColors.terre
        : (jouable ? AppColors.or : Colors.transparent);

    return Semantics(
      button: jouable,
      label: libelle,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: active ? 1.12 : 1.0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: AspectRatio(
            aspectRatio: 1,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final taille = constraints.maxWidth;
                final remplissage = (graines / 20).clamp(0.0, 1.0);
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: bordure,
                      width: active ? 3.0 : 2.5,
                    ),
                    gradient: const RadialGradient(
                      center: Alignment(0, -0.3),
                      colors: [Color(0xFF2B170A), Color(0xFF120A04)],
                    ),
                    boxShadow: [
                      if (capturee)
                        BoxShadow(
                          color: AppColors.terre.withValues(alpha: 0.85),
                          blurRadius: 22,
                          spreadRadius: 2,
                        ),
                      if (active)
                        BoxShadow(
                          color: AppColors.or.withValues(alpha: 0.7),
                          blurRadius: 20,
                          spreadRadius: 1,
                        ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Niveau de remplissage (profondeur du creux).
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            widthFactor: 1,
                            heightFactor: remplissage,
                            child: Container(
                              color: AppColors.or.withValues(alpha: 0.18),
                            ),
                          ),
                        ),
                        // Ombre interne en haut pour l'effet de creux.
                        Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            height: taille * 0.22,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.45),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Graines en volume.
                        Padding(
                          padding: EdgeInsets.all(taille * 0.08),
                          child: GrainesPile(
                            graines: graines,
                            tailleCellule: taille,
                          ),
                        ),
                        // Compteur dénombrable, lisible sur les graines.
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            margin: EdgeInsets.only(bottom: taille * 0.04),
                            padding: EdgeInsets.symmetric(
                              horizontal: taille * 0.08,
                              vertical: taille * 0.015,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(taille),
                            ),
                            child: Text(
                              '$graines',
                              style: TextStyle(
                                color: AppColors.creme,
                                fontWeight: FontWeight.w700,
                                fontSize: (taille * 0.16).clamp(10.0, 18.0),
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                        // Numéro de la case, discret.
                        Align(
                          alignment: Alignment.topLeft,
                          child: Padding(
                            padding: EdgeInsets.all(taille * 0.08),
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: AppColors.creme.withValues(alpha: 0.5),
                                fontSize: (taille * 0.12).clamp(8.0, 12.0),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
