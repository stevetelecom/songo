import 'dart:math';

import 'game_state.dart';
import 'rules_config.dart';

/// Moteur du jeu de Songo (Dart pur, indépendant de Flutter).
///
/// Indices du plateau : 0..6 = camp Sud, 7..13 = camp Nord.
/// Le semis suit le circuit S1 → S2 → … → S7 → N1 → … → N7 → S1.
/// La « case 7 » d'un joueur est sa dernière case avant le camp adverse.
class SongoEngine {
  const SongoEngine([this.config = const RulesConfig()]);

  final RulesConfig config;

  int get _n => config.casesParCamp;
  int get _total => config.totalCases;

  /// Le joueur [p] possède-t-il la case [i] ?
  bool appartient(Player p, int i) => i >= p.index * _n && i < (p.index + 1) * _n;

  bool _capturable(int nb) =>
      nb >= config.captureMin && nb <= config.captureMax;

  /// Cases qui reçoivent une graine pour un coup donné, dans l'ordre.
  List<int> cheminSemis(List<int> cases, int depart, Player joueur) {
    final nb = cases[depart];
    final chemin = <int>[];
    if (nb <= config.grandSemisSeuil) {
      for (var k = 1; k <= nb; k++) {
        chemin.add((depart + k) % _total);
      }
    } else {
      // Grand semis : un tour complet sans remplir la case de départ,
      // puis le reste est semé uniquement chez l'adversaire.
      for (var k = 1; k < _total; k++) {
        chemin.add((depart + k) % _total);
      }
      final premiereAdverse = joueur.adversaire.index * _n;
      for (var k = 0; k < nb - (_total - 1); k++) {
        chemin.add(premiereAdverse + k % _n);
      }
    }
    return chemin;
  }

  /// Nombre de graines qu'un coup envoie dans le camp adverse.
  int grainesEnvoyeesAdversaire(GameState etat, int depart, Player joueur) {
    final adv = joueur.adversaire;
    return cheminSemis(etat.cases, depart, joueur)
        .where((x) => appartient(adv, x))
        .length;
  }

  /// Coups autorisés pour le joueur courant (solidarité et restriction de la
  /// case 7 comprises).
  List<int> coupsLegaux(GameState etat) {
    final p = etat.courant;
    final adv = p.adversaire;
    final debut = p.index * _n;

    var coups = <int>[
      for (var i = debut; i < debut + _n; i++)
        if (etat.cases[i] > 0) i,
    ];

    // Solidarité : adversaire vide → apporter au moins [seuilNourrir] graines,
    // sinon le maximum ; si aucun coup n'atteint son camp, la partie s'arrête.
    final debutAdv = adv.index * _n;
    final advAGraines = etat.cases
        .sublist(debutAdv, debutAdv + _n)
        .any((x) => x > 0);
    if (config.obligationNourrir && !advAGraines) {
      final apports = <int, int>{
        for (final i in coups) i: grainesEnvoyeesAdversaire(etat, i, p),
      };
      final suffisants = coups
          .where((i) => apports[i]! >= config.seuilNourrir)
          .toList();
      if (suffisants.isNotEmpty) {
        coups = suffisants;
      } else {
        final maxApport = apports.values.fold<int>(
          0,
          (a, b) => b > a ? b : a,
        );
        coups = maxApport <= 0
            ? <int>[]
            : coups.where((i) => apports[i] == maxApport).toList();
      }
    }

    // Interdit de semer 1 ou 2 graines chez l'adversaire depuis la case 7,
    // sauf si c'est le seul coup possible.
    if (config.restrictionCase7) {
      final case7 = debut + _n - 1;
      final filtres = coups
          .where((i) => !(i == case7 && etat.cases[i] < 3))
          .toList();
      return filtres.isNotEmpty ? filtres : coups;
    }
    return coups;
  }

  /// La partie est finie quand un joueur atteint le seuil, quand il reste
  /// moins de [RulesConfig.grainesFinPartie] graines sur le plateau, quand le
  /// joueur courant ne peut plus jouer, ou quand [RulesConfig.coupsMaxSansPrise]
  /// coups consécutifs ont été joués sans capture (partie nulle).
  bool estTerminee(GameState etat) {
    if (etat.greniers.any((g) => g >= config.seuilVictoire)) {
      return true;
    }
    if (etat.coupsSansPrise >= config.coupsMaxSansPrise) {
      return true;
    }
    final totalPlateau = etat.cases.fold<int>(0, (a, b) => a + b);
    if (totalPlateau < config.grainesFinPartie) {
      return true;
    }
    return coupsLegaux(etat).isEmpty;
  }

  /// Joue le coup [depart] : semis puis capture.
  /// Lève une [ArgumentError] si le coup est illégal.
  ResultatCoup jouer(GameState etat, int depart) {
    if (!coupsLegaux(etat).contains(depart)) {
      throw ArgumentError('Coup illégal : case $depart');
    }
    final cases = List<int>.of(etat.cases);
    final greniers = List<int>.of(etat.greniers);
    final joueur = etat.courant;
    final adv = joueur.adversaire;

    final nb = cases[depart];
    final chemin = cheminSemis(cases, depart, joueur);
    final case7 = joueur.index * _n + _n - 1;

    // 1. Semis
    cases[depart] = 0;
    for (final x in chemin) {
      cases[x]++;
    }

    // 2. Case 7 contrainte : 1 ou 2 graines semées chez l'adversaire
    //    reviennent à l'adversaire (le coup est joué, sans prise).
    if (config.restrictionCase7 && depart == case7 && nb < 3) {
      var transferees = 0;
      for (final x in chemin) {
        if (appartient(adv, x) && cases[x] > 0) {
          cases[x]--;
          transferees++;
        }
      }
      greniers[adv.index] += transferees;
      return ResultatCoup(
        etat: GameState(
          cases: cases,
          greniers: greniers,
          courant: adv,
          dernierJoueur: joueur,
          coupsSansPrise: etat.coupsSansPrise + 1,
        ),
        chemin: chemin,
        captures: const <int>[],
        grainesCapturees: 0,
      );
    }

    // 3. Prises
    final derniere = chemin.last;
    final debutAdv = adv.index * _n;
    final totalAdv = cases.sublist(debutAdv, debutAdv + _n).fold<int>(
      0,
      (a, x) => a + x,
    );
    final retraits = <int, int>{};
    final captures = <int>[];

    if (appartient(adv, derniere)) {
      if (derniere == debutAdv) {
        // Arrivée sur la première case adverse.
        final tourComplet = nb > config.grandSemisSeuil;
        if (tourComplet && config.captureCase1ApresTourComplet > 0) {
          final n = min(config.captureCase1ApresTourComplet, cases[derniere]);
          if (n > 0) {
            retraits[derniere] = n;
            captures.add(derniere);
          }
        } else if (config.capturePremiereCaseAdverse &&
            _capturable(cases[derniere])) {
          for (
            var k = derniere;
            appartient(adv, k) && _capturable(cases[k]);
            k--
          ) {
            retraits[k] = cases[k];
            captures.add(k);
          }
        }
      } else if (_capturable(cases[derniere])) {
        // Prise simple puis chaîne sur les cases précédentes.
        for (
          var k = derniere;
          appartient(adv, k) && _capturable(cases[k]);
          k--
        ) {
          retraits[k] = cases[k];
          captures.add(k);
        }
      }
    }

    var totalRetire = retraits.values.fold<int>(0, (a, b) => a + b);
    if (config.annulerCaptureTotale &&
        totalRetire > 0 &&
        totalRetire == totalAdv) {
      retraits.clear();
      captures.clear();
      totalRetire = 0;
    }

    for (final e in retraits.entries) {
      cases[e.key] -= e.value;
    }
    greniers[joueur.index] += totalRetire;

    return ResultatCoup(
      etat: GameState(
        cases: cases,
        greniers: greniers,
        courant: adv,
        dernierJoueur: joueur,
        // Un coup qui capture remet le compteur à zéro.
        coupsSansPrise: totalRetire > 0 ? 0 : etat.coupsSansPrise + 1,
      ),
      chemin: chemin,
      captures: captures,
      grainesCapturees: totalRetire,
    );
  }

  /// Scores finaux de la partie.
  ///
  /// Si personne n'a atteint le seuil de victoire, les graines restantes
  /// reviennent au propriétaire de leur camp (fin par manque de graines ou
  /// solidarité impossible).
  List<int> scoresFinaux(GameState etat) {
    final scores = List<int>.of(etat.greniers);
    if (etat.greniers.any((g) => g >= config.seuilVictoire)) {
      return scores;
    }
    final totalPlateau = etat.cases.fold<int>(0, (a, b) => a + b);
    final terminee =
        totalPlateau < config.grainesFinPartie ||
        etat.coupsSansPrise >= config.coupsMaxSansPrise ||
        coupsLegaux(etat).isEmpty;
    if (!terminee) {
      return scores;
    }
    for (var i = 0; i < config.totalCases; i++) {
      final proprietaire = i < config.casesParCamp ? Player.sud : Player.nord;
      scores[proprietaire.index] += etat.cases[i];
    }
    return scores;
  }

  /// Vainqueur de la partie terminée, ou null en cas de match nul.
  ///
  /// Aucun joueur ne peut gagner sans avoir dépassé le seuil de match nul :
  /// un score de 38 à 32 est donc nul.
  Player? vainqueur(GameState etat) {
    final s = scoresFinaux(etat);
    if (s[0] > config.seuilMatchNul) {
      return Player.sud;
    }
    if (s[1] > config.seuilMatchNul) {
      return Player.nord;
    }
    return null;
  }
}
