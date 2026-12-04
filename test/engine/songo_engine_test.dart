import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:songo/engine/game_state.dart';
import 'package:songo/engine/rules_config.dart';
import 'package:songo/engine/songo_engine.dart';

/// Construit un état de test à partir des 7 cases Sud et des 7 cases Nord.
GameState etat(
  List<int> sud,
  List<int> nord, {
  Player courant = Player.sud,
  List<int> greniers = const [0, 0],
  Player? dernier,
}) {
  return GameState(
    cases: [...sud, ...nord],
    greniers: greniers,
    courant: courant,
    dernierJoueur: dernier,
  );
}

void main() {
  const moteur = SongoEngine();

  test('position de départ : 14 cases de 5 graines, 70 au total', () {
    final s = GameState.initial(const RulesConfig());
    expect(s.cases.length, 14);
    expect(s.cases.every((x) => x == 5), isTrue);
    expect(s.cases.fold<int>(0, (a, b) => a + b), 70);
    expect(moteur.coupsLegaux(s).length, 7);
  });

  test('semis simple sans capture', () {
    final s = GameState.initial(const RulesConfig());
    final r = moteur.jouer(s, 0);
    expect(r.chemin, [1, 2, 3, 4, 5]);
    expect(r.etat.cases[0], 0);
    expect(r.etat.cases.sublist(1, 6).every((x) => x == 6), isTrue);
    expect(r.captures, isEmpty);
    expect(r.etat.courant, Player.nord);
  });

  test('capture simple dans une case adverse', () {
    final s = etat([0, 0, 0, 0, 0, 3, 0], [0, 1, 0, 5, 0, 0, 0]);
    final r = moteur.jouer(s, 5);
    expect(r.captures, [8]);
    expect(r.etat.greniers[0], 2);
    expect(r.etat.cases[8], 0);
  });

  test('pas de capture si le semis finit dans la première case adverse', () {
    final s = etat([0, 0, 0, 0, 0, 2, 0], [1, 0, 0, 0, 5, 0, 0]);
    final r = moteur.jouer(s, 5);
    expect(r.captures, isEmpty);
    expect(r.etat.cases[7], 2);
    expect(r.etat.greniers[0], 0);
  });

  test('capture en chaîne sur les cases précédentes', () {
    final s = etat([0, 0, 0, 0, 4, 0, 0], [1, 1, 0, 0, 0, 5, 0]);
    final r = moteur.jouer(s, 4);
    expect(r.captures, [8, 7]);
    expect(r.etat.greniers[0], 4);
    expect(r.etat.cases[12], 5);
  });

  test('capture totale annulée', () {
    final s = etat([0, 0, 0, 0, 4, 0, 0], [1, 1, 0, 0, 0, 0, 0]);
    final r = moteur.jouer(s, 4);
    expect(r.captures, isEmpty);
    expect(r.etat.greniers[0], 0);
    expect(r.etat.cases[7], 2);
    expect(r.etat.cases[8], 2);
  });

  test('grand semis : tour complet puis reste chez l adversaire', () {
    final s = etat([14, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0]);
    final r = moteur.jouer(s, 0);
    expect(r.chemin.length, 14);
    expect(r.etat.cases[0], 0);
    expect(r.etat.cases.sublist(1, 7).every((x) => x == 1), isTrue);
    expect(r.etat.cases[7], 2);
    expect(r.etat.cases.sublist(8).every((x) => x == 1), isTrue);
  });

  test('obligation de nourrir un adversaire sans graines', () {
    final s = etat([3, 0, 0, 0, 0, 2, 0], [0, 0, 0, 0, 0, 0, 0]);
    expect(moteur.coupsLegaux(s), [5]);
  });

  test('restriction de la case 7, sauf coup unique', () {
    final a = etat([0, 0, 0, 0, 0, 1, 2], [0, 0, 0, 0, 0, 0, 5]);
    expect(moteur.coupsLegaux(a), [5]);
    final b = etat([0, 0, 0, 0, 0, 0, 2], [0, 0, 0, 0, 0, 0, 5]);
    expect(moteur.coupsLegaux(b), [6]);
  });

  test(
    'fin de partie : joueur bloqué, les graines restantes au dernier joueur',
    () {
      final s = etat(
        [0, 0, 0, 0, 0, 0, 0],
        [5, 0, 0, 0, 0, 0, 0],
        greniers: const [10, 12],
        dernier: Player.nord,
      );
      expect(moteur.estTerminee(s), isTrue);
      expect(moteur.scoresFinaux(s), [10, 17]);
      expect(moteur.vainqueur(s), Player.nord);
    },
  );

  test('fin de partie : seuil de victoire atteint', () {
    final s = etat(
      [1, 0, 0, 0, 0, 0, 0],
      [1, 0, 0, 0, 0, 0, 0],
      greniers: const [40, 0],
    );
    expect(moteur.estTerminee(s), isTrue);
    expect(moteur.vainqueur(s), Player.sud);
  });

  test('un coup illégal lève une erreur', () {
    final s = GameState.initial(const RulesConfig());
    expect(() => moteur.jouer(s, 7), throwsArgumentError);
  });

  test('conservation des 70 graines sur 200 parties aléatoires', () {
    final hasard = Random(42);
    var terminees = 0;
    for (var g = 0; g < 200; g++) {
      var s = GameState.initial(const RulesConfig());
      var coups = 0;
      while (!moteur.estTerminee(s) && coups < 3000) {
        final legaux = moteur.coupsLegaux(s);
        s = moteur.jouer(s, legaux[hasard.nextInt(legaux.length)]).etat;
        coups++;
        final total =
            s.cases.fold<int>(0, (a, b) => a + b) +
            s.greniers.fold<int>(0, (a, b) => a + b);
        expect(total, 70);
      }
      if (moteur.estTerminee(s)) {
        terminees++;
      }
    }
    expect(terminees, greaterThan(0));
  });
}
