import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Pile de graines rendues en volume à l'intérieur d'une case.
///
/// Chaque graine est une sphère ombrée (dégradé radial + ombre portée) pour
/// donner une impression de relief. Le nombre reste exact : au-delà de
/// [_maxVisibles], la pile est complétée par le compteur affiché à côté.
class GrainesPile extends StatelessWidget {
  const GrainesPile({
    super.key,
    required this.graines,
    required this.tailleCellule,
  });

  final int graines;
  final double tailleCellule;

  /// Nombre maximal de graines dessinées individuellement.
  static const int _maxVisibles = 16;

  /// Rayon de la pile, en fraction du rayon de la case.
  static const double _rayon = 0.62;

  @override
  Widget build(BuildContext context) {
    if (graines <= 0) {
      return const SizedBox.expand();
    }
    final visibles = math.min(graines, _maxVisibles);
    final diametre = _diametre(visibles);
    final positions = _positions(visibles);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: Stack(
        key: ValueKey<int>(visibles),
        alignment: Alignment.center,
        children: [
          for (var i = 0; i < visibles; i++)
            Align(
              alignment: positions[i],
              child: _GraineUnique(diametre: diametre, index: i),
            ),
        ],
      ),
    );
  }

  /// Diamètre d'une graine pour que la pile reste lisible.
  double _diametre(int visibles) {
    final brut = 0.68 * tailleCellule / math.sqrt(visibles);
    return brut.clamp(tailleCellule * 0.13, tailleCellule * 0.34);
  }

  /// Répartition en spirale dorée, du centre vers l'extérieur.
  static List<Alignment> _positions(int nombre) {
    const or = 2.399963229728653;
    return List<Alignment>.generate(nombre, (i) {
      if (nombre == 1) {
        return Alignment.center;
      }
      final angle = i * or;
      final rayon = _rayon * math.sqrt((i + 0.5) / nombre);
      return Alignment(math.cos(angle) * rayon, math.sin(angle) * rayon * 0.85);
    });
  }
}

/// Graines en volume qui tombent du ciel derrière le plateau.
///
/// Chaque graine descend à sa propre vitesse, oscille latéralement et
/// s'estompe en bas : un arrière-plan animé, non interactif.
class FondGraines3D extends StatefulWidget {
  const FondGraines3D({super.key, this.nombre = 18});

  /// Nombre de graines animées.
  final int nombre;

  @override
  State<FondGraines3D> createState() => _FondGraines3DState();
}

class _FondGraines3DState extends State<FondGraines3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controleur = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  )..repeat();

  /// Angle d'or, pour espacer les trajectoires sans alignement visible.
  static const double _or = 2.399963229728653;

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, contraintes) {
          final largeur = contraintes.maxWidth;
          final hauteur = contraintes.maxHeight;
          return AnimatedBuilder(
            animation: _controleur,
            builder: (context, _) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var i = 0; i < widget.nombre; i++)
                    _graine(i, largeur, hauteur),
                ],
              );
            },
          );
        },
      ),
    );
  }

  /// Positionne et fait tomber une graine du ciel.
  Widget _graine(int index, double largeur, double hauteur) {
    final t = _controleur.value;
    final phase = index * _or;
    // Vitesses distinctes : la chute reste naturelle, jamais synchronisée.
    final vitesse = 0.35 + (index % 5) * 0.13;
    final chute = (t * vitesse + index / widget.nombre) % 1.0;
    // Départ au-dessus du cadre, sortie sous le bas du cadre.
    final y = -0.12 + chute * 1.24;
    final balancement =
        math.sin(t * 2 * math.pi * 1.6 + phase) * largeur * 0.035;
    final baseX = (index * _or / (2 * math.pi)) % 1.0;
    final cx = baseX * largeur + balancement;
    final taille = 8.0 + (index % 4) * 3.6;
    // Apparition en haut, disparition en bas.
    final opacite =
        (math.sin(chute * math.pi)).clamp(0.0, 1.0) *
        (0.16 + (index % 3) * 0.05);
    return Positioned(
      left: cx - taille / 2,
      top: y * hauteur - taille / 2,
      child: Opacity(
        opacity: opacite,
        child: Transform.rotate(
          angle: math.sin(t * 2 * math.pi + phase) * 0.35,
          child: _GraineUnique(diametre: taille, index: index),
        ),
      ),
    );
  }
}

/// Une graine unique : sphère dorée avec reflet et ombre portée.
class _GraineUnique extends StatelessWidget {
  const _GraineUnique({required this.diametre, required this.index});

  final double diametre;
  final int index;

  /// Teintes légèrement variées pour un aspect naturel.
  static const List<Color> _bases = <Color>[
    Color(0xFFE8B040),
    Color(0xFFF0C05A),
    Color(0xFFD79A32),
    Color(0xFFC77A2E),
  ];

  @override
  Widget build(BuildContext context) {
    final base = _bases[index % _bases.length];
    final sombre = Color.lerp(base, const Color(0xFF4A2C16), 0.55)!;
    final clair = Color.lerp(base, Colors.white, 0.65)!;
    return Container(
      width: diametre,
      height: diametre,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.38, -0.45),
          radius: 0.95,
          colors: <Color>[clair, base, sombre],
          stops: const <double>[0, 0.55, 1],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: diametre * 0.45,
            offset: Offset(0, diametre * 0.22),
          ),
        ],
      ),
      child: Align(
        alignment: const Alignment(-0.4, -0.45),
        child: Container(
          width: diametre * 0.24,
          height: diametre * 0.24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.55),
          ),
        ),
      ),
    );
  }
}
