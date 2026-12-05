import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:songo/engine/game_state.dart';
import 'package:songo/engine/rules_config.dart';
import 'package:songo/engine/songo_ai.dart';
import 'package:songo/engine/songo_engine.dart';

void main() {
  const moteur = SongoEngine();

  test('l IA choisit toujours un coup légal, à tous les niveaux', () {
    final ia = SongoAI(moteur, hasard: Random(1));
    final s = GameState.initial(const RulesConfig());
    for (final niveau in Niveau.values) {
      final coup = ia.choisirCoup(s, niveau);
      expect(moteur.coupsLegaux(s), contains(coup));
    }
  });

  test('l IA lève une erreur si aucun coup n est possible', () {
    final ia = SongoAI(moteur);
    final bloque = GameState(
      cases: List.filled(14, 0),
      greniers: const [0, 0],
      courant: Player.sud,
    );
    expect(() => ia.choisirCoup(bloque, Niveau.moyen), throwsStateError);
  });

  test('IA moyenne bat le joueur au hasard (au moins 8 parties sur 12)', () {
    final hasard = Random(7);
    final ia = SongoAI(moteur, hasard: Random(3));
    var victoires = 0;
    for (var g = 0; g < 12; g++) {
      final joueurIa = g.isEven ? Player.sud : Player.nord;
      var s = GameState.initial(const RulesConfig());
      var coups = 0;
      while (!moteur.estTerminee(s) && coups < 600) {
        final int coup;
        if (s.courant == joueurIa) {
          coup = ia.choisirCoup(s, Niveau.moyen);
        } else {
          final legaux = moteur.coupsLegaux(s);
          coup = legaux[hasard.nextInt(legaux.length)];
        }
        s = moteur.jouer(s, coup).etat;
        coups++;
      }
      if (moteur.estTerminee(s) && moteur.vainqueur(s) == joueurIa) {
        victoires++;
      }
    }
    expect(victoires, greaterThanOrEqualTo(8));
  }, timeout: const Timeout(Duration(minutes: 3)));
}
