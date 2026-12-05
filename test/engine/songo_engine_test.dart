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
  int coupsSansPrise = 0,
}) {
  return GameState(
    cases: [...sud, ...nord],
    greniers: greniers,
    courant: courant,
    dernierJoueur: dernier,
    coupsSansPrise: coupsSansPrise,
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
    // 14 graines : la dernière tombe en N1 et le grand semis récolte 1 graine.
    expect(r.etat.cases[7], 1);
    expect(r.etat.cases.sublist(8).every((x) => x == 1), isTrue);
    expect(r.captures, [7]);
    expect(r.etat.greniers[0], 1);
  });

  test('T03 : S3 avec 16 graines se termine en N3', () {
    final s = etat([0, 0, 16, 0, 0, 0, 0], [0, 0, 5, 0, 0, 0, 0]);
    final r = moteur.jouer(s, 2);
    expect(r.chemin.length, 16);
    expect(r.chemin.last, 9); // N3
    expect(r.etat.cases[2], 0);
    // N3 = 5 + 1 (tour complet) + 1 (reste) = 7, donc pas de prise.
    expect(r.etat.cases[9], 7);
    expect(r.captures, isEmpty);
  });

  test('T05 : S7 avec 14 graines récolte 1 graine en N1', () {
    final s = etat([0, 0, 0, 0, 0, 0, 14], [0, 0, 0, 0, 0, 0, 0]);
    final r = moteur.jouer(s, 6);
    expect(r.chemin.last, 7); // N1
    expect(r.captures, [7]);
    expect(r.etat.cases[7], 1);
    expect(r.etat.greniers[0], 1);
  });

  test('case 1 après tour complet : la prise partielle respecte l interdit', () {
    final s = etat([0, 0, 0, 0, 0, 0, 14], [0, 0, 5, 0, 0, 0, 0]);
    final r = moteur.jouer(s, 6);
    expect(r.captures, [7]);
    expect(r.etat.cases[7], 1);
    expect(r.etat.greniers[0], 1);
  });

  test('solidarité : priorité aux coups apportant au moins 7 graines', () {
    final s = etat([14, 2, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0]);
    expect(moteur.coupsLegaux(s), [0]);
  });

  test('solidarité : sinon on joue le coup qui apporte le maximum', () {
    final s = etat([2, 0, 0, 0, 0, 3, 6], [0, 0, 0, 0, 0, 0, 0]);
    // S7 apporte 6 graines, S6 en apporte 2, S1 aucune.
    expect(moteur.coupsLegaux(s), [6]);
  });

  test('solidarité impossible : la partie est terminée', () {
    final s = etat([6, 5, 4, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0]);
    expect(moteur.coupsLegaux(s), isEmpty);
    expect(moteur.estTerminee(s), isTrue);
    expect(moteur.scoresFinaux(s), [15, 0]);
    expect(moteur.vainqueur(s), isNull);
  });

  test('case 7 contrainte : les graines reviennent à l adversaire', () {
    final s = etat([0, 0, 0, 0, 0, 0, 2], [5, 4, 0, 0, 0, 0, 0]);
    expect(moteur.coupsLegaux(s), [6]);
    final r = moteur.jouer(s, 6);
    expect(r.captures, isEmpty);
    expect(r.grainesCapturees, 0);
    expect(r.etat.greniers, [0, 2]);
    expect(r.etat.cases[7], 5);
    expect(r.etat.cases[8], 4);
  });

  test('restriction de la case 7, sauf coup unique', () {
    final a = etat([0, 0, 0, 0, 0, 1, 2], [0, 0, 0, 0, 0, 0, 5]);
    expect(moteur.coupsLegaux(a), [5]);
    final b = etat([0, 0, 0, 0, 0, 0, 2], [0, 0, 0, 0, 0, 0, 5]);
    expect(moteur.coupsLegaux(b), [6]);
  });

  test('fin de partie : moins de 10 graines, chacun reprend son camp', () {
    final s = etat(
      [2, 0, 0, 0, 0, 0, 0],
      [7, 0, 0, 0, 0, 0, 0],
      greniers: const [10, 10],
      dernier: Player.sud,
    );
    expect(moteur.estTerminee(s), isTrue);
    expect(moteur.scoresFinaux(s), [12, 17]);
    // Aucun joueur ne dépasse 39 : match nul.
    expect(moteur.vainqueur(s), isNull);
  });

  test('fin de partie : un score de 38 à 32 est nul', () {
    final s = etat(
      [0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0],
      greniers: const [38, 32],
      dernier: Player.sud,
    );
    expect(moteur.estTerminee(s), isTrue);
    expect(moteur.scoresFinaux(s), [38, 32]);
    expect(moteur.vainqueur(s), isNull);
  });

  test('garde-fou : partie nulle après 100 coups sans prise', () {
    final s = etat(
      [5, 5, 5, 5, 5, 5, 5],
      [5, 5, 5, 5, 5, 5, 5],
      coupsSansPrise: 99,
    );
    final r = moteur.jouer(s, 0);
    expect(r.grainesCapturees, 0);
    expect(r.etat.coupsSansPrise, 100);
    expect(moteur.estTerminee(r.etat), isTrue);
    // Aucun joueur ne dépasse 39 graines : la partie est nulle.
    expect(moteur.vainqueur(r.etat), isNull);
  });

  test('une capture remet le compteur de coups sans prise à zéro', () {
    final s = etat(
      [0, 0, 0, 0, 0, 3, 0],
      [0, 1, 0, 5, 0, 0, 0],
      coupsSansPrise: 40,
    );
    final r = moteur.jouer(s, 5);
    expect(r.grainesCapturees, 2);
    expect(r.etat.coupsSansPrise, 0);
  });

  test('le compteur de coups sans prise démarre à zéro', () {
    final s = GameState.initial(const RulesConfig());
    expect(s.coupsSansPrise, 0);
    expect(const RulesConfig().coupsMaxSansPrise, 100);
    final r = moteur.jouer(s, 0);
    expect(r.etat.coupsSansPrise, 1);
  });

  test('fin de partie : seuil de victoire atteint', () {
    final s = etat(
      [1, 0, 0, 0, 0, 0, 0],
      [1, 0, 0, 0, 0, 0, 0],
      greniers: const [40, 0],
    );
    expect(moteur.estTerminee(s), isTrue);
    expect(moteur.scoresFinaux(s), [40, 0]);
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
