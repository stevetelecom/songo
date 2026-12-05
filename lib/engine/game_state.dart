import 'rules_config.dart';

/// Les deux joueurs. Sud occupe les indices 0..6, Nord les indices 7..13.
enum Player {
  sud,
  nord;

  Player get adversaire => this == Player.sud ? Player.nord : Player.sud;
}

/// État immuable d'une partie : on ne le modifie jamais, on en crée un nouveau.
class GameState {
  GameState({
    required List<int> cases,
    required List<int> greniers,
    required this.courant,
    this.dernierJoueur,
    this.coupsSansPrise = 0,
  }) : cases = List.unmodifiable(cases),
       greniers = List.unmodifiable(greniers);

  /// Position de départ : toutes les cases contiennent le même nombre de graines.
  factory GameState.initial(RulesConfig config, {Player premier = Player.sud}) {
    return GameState(
      cases: List.filled(config.totalCases, config.grainesInitiales),
      greniers: const [0, 0],
      courant: premier,
    );
  }

  /// Graines par case (indices 0..13, dans l'ordre du circuit de semis).
  final List<int> cases;

  /// Graines capturées : [sud, nord].
  final List<int> greniers;

  /// Joueur dont c'est le tour.
  final Player courant;

  /// Dernier joueur ayant joué (information d'affichage).
  final Player? dernierJoueur;

  /// Coups consécutifs joués sans aucune capture (garde-fou anti-partie
  /// infinie : au-delà de [RulesConfig.coupsMaxSansPrise], la partie est nulle).
  final int coupsSansPrise;
}

/// Résultat d'un coup : le nouvel état et le détail utile à l'animation.
class ResultatCoup {
  const ResultatCoup({
    required this.etat,
    required this.chemin,
    required this.captures,
    required this.grainesCapturees,
  });

  final GameState etat;

  /// Cases qui ont reçu une graine, dans l'ordre du semis.
  final List<int> chemin;

  /// Cases capturées (vide s'il n'y a pas de capture).
  final List<int> captures;

  final int grainesCapturees;
}
