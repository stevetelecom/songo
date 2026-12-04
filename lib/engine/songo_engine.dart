import 'game_state.dart';
import 'rules_config.dart';

/// Moteur du jeu de Songo (Dart pur, indépendant de Flutter).
///
/// Indices du plateau : 0..6 = camp Sud, 7..13 = camp Nord.
/// Le semis suit le sens horaire : la case i envoie sa graine vers i + 1.
/// La "case 7" d'un joueur est sa dernière case avant le camp adverse.
class SongoEngine {
  const SongoEngine([this.config = const RulesConfig()]);

  final RulesConfig config;

  int get _n => config.casesParCamp;
  int get _total => config.totalCases;

  /// Le joueur [p] possède-t-il la case [i] ?
  bool appartient(Player p, int i) =>
      i >= p.index * _n && i < (p.index + 1) * _n;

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

  /// Coups autorisés pour le joueur courant (obligation de nourrir et
  /// restriction de la case 7 comprises).
  List<int> coupsLegaux(GameState etat) {
    final p = etat.courant;
    final adv = p.adversaire;
    final debut = p.index * _n;

    var coups = <int>[
      for (var i = debut; i < debut + _n; i++)
        if (etat.cases[i] > 0) i,
    ];

    // Obligation de nourrir un adversaire sans graines.
    final debutAdv = adv.index * _n;
    final advAGraines = etat.cases
        .sublist(debutAdv, debutAdv + _n)
        .any((x) => x > 0);
    if (config.obligationNourrir && !advAGraines) {
      coups = coups
          .where(
            (i) => cheminSemis(etat.cases, i, p).any((x) => appartient(adv, x)),
          )
          .toList();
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

  /// La partie est finie quand un joueur atteint le seuil ou ne peut plus jouer.
  bool estTerminee(GameState etat) {
    if (etat.greniers.any((g) => g >= config.seuilVictoire)) {
      return true;
    }
    return coupsLegaux(etat).isEmpty;
  }

  /// Joue le coup [depart] : semis puis capture en chaîne.
  /// Lève une [ArgumentError] si le coup est illégal.
  ResultatCoup jouer(GameState etat, int depart) {
    if (!coupsLegaux(etat).contains(depart)) {
      throw ArgumentError('Coup illégal : case $depart');
    }
    final cases = List<int>.of(etat.cases);
    final greniers = List<int>.of(etat.greniers);
    final joueur = etat.courant;
    final adv = joueur.adversaire;

    // 1. Semis
    final chemin = cheminSemis(cases, depart, joueur);
    cases[depart] = 0;
    for (final x in chemin) {
      cases[x]++;
    }

    // 2. Capture : dernière graine chez l'adversaire, puis cases précédentes
    final derniere = chemin.last;
    final debutAdv = adv.index * _n;
    var captures = <int>[];
    final premiereOk =
        config.capturePremiereCaseAdverse || derniere != debutAdv;
    if (appartient(adv, derniere) &&
        premiereOk &&
        _capturable(cases[derniere])) {
      for (var k = derniere; appartient(adv, k) && _capturable(cases[k]); k--) {
        captures.add(k);
      }
    }

    // 3. Une capture qui viderait tout le camp adverse est annulée
    if (config.annulerCaptureTotale && captures.isNotEmpty) {
      final totalCapture = captures.fold<int>(0, (a, x) => a + cases[x]);
      final totalAdv = cases
          .sublist(debutAdv, debutAdv + _n)
          .fold<int>(0, (a, x) => a + x);
      if (totalCapture == totalAdv) {
        captures = [];
      }
    }

    var gain = 0;
    for (final x in captures) {
      gain += cases[x];
      cases[x] = 0;
    }
    greniers[joueur.index] += gain;

    return ResultatCoup(
      etat: GameState(
        cases: cases,
        greniers: greniers,
        courant: adv,
        dernierJoueur: joueur,
      ),
      chemin: chemin,
      captures: captures,
      grainesCapturees: gain,
    );
  }

  /// Scores finaux : si un joueur est bloqué, les graines restantes vont
  /// à celui qui a joué en dernier.
  List<int> scoresFinaux(GameState etat) {
    final scores = List<int>.of(etat.greniers);
    final seuil = etat.greniers.any((g) => g >= config.seuilVictoire);
    if (!seuil && coupsLegaux(etat).isEmpty && etat.dernierJoueur != null) {
      scores[etat.dernierJoueur!.index] += etat.cases.fold<int>(
        0,
        (a, x) => a + x,
      );
    }
    return scores;
  }

  /// Vainqueur de la partie terminée, ou null en cas de match nul.
  Player? vainqueur(GameState etat) {
    final s = scoresFinaux(etat);
    if (s[0] == s[1]) {
      return null;
    }
    return s[0] > s[1] ? Player.sud : Player.nord;
  }
}
