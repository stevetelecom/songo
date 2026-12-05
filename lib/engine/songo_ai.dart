import 'dart:math';

import 'game_state.dart';
import 'songo_engine.dart';

/// Niveaux de difficulté de l'IA.
enum Niveau { facile, moyen, difficile }

/// IA du Songo : algorithme Minimax avec élagage alpha-bêta.
/// Dart pur : elle s'appuie uniquement sur [SongoEngine].
class SongoAI {
  SongoAI(this.moteur, {Random? hasard}) : _hasard = hasard ?? Random();

  final SongoEngine moteur;
  final Random _hasard;

  static const int _infini = 1 << 20;

  /// Profondeur de recherche selon le niveau.
  static int profondeur(Niveau niveau) => switch (niveau) {
    Niveau.facile => 1,
    Niveau.moyen => 3,
    Niveau.difficile => 5,
  };

  /// Choisit le meilleur coup légal pour le joueur courant.
  /// Lève une [StateError] si aucun coup n'est possible.
  int choisirCoup(GameState etat, Niveau niveau) {
    final coups = moteur.coupsLegaux(etat);
    if (coups.isEmpty) {
      throw StateError('Aucun coup possible');
    }
    if (coups.length == 1) {
      return coups.first;
    }
    // Niveau facile : une fois sur deux, un coup au hasard.
    if (niveau == Niveau.facile && _hasard.nextDouble() < 0.5) {
      return coups[_hasard.nextInt(coups.length)];
    }

    final prof = profondeur(niveau);
    var meilleurScore = -_infini;
    final meilleurs = <int>[];
    for (final coup in coups) {
      final suivant = moteur.jouer(etat, coup).etat;
      final score = _minimax(
        suivant,
        prof - 1,
        -_infini,
        _infini,
        etat.courant,
      );
      if (score > meilleurScore) {
        meilleurScore = score;
        meilleurs
          ..clear()
          ..add(coup);
      } else if (score == meilleurScore) {
        meilleurs.add(coup);
      }
    }
    // Parmi les coups équivalents, on varie le jeu.
    return meilleurs[_hasard.nextInt(meilleurs.length)];
  }

  /// Évaluation du point de vue de [moi] : différence de graines capturées.
  /// Une partie terminée utilise les scores finaux, avec un bonus de victoire.
  int _evaluer(GameState etat, Player moi) {
    final terminee = moteur.estTerminee(etat);
    final scores = terminee ? moteur.scoresFinaux(etat) : etat.greniers;
    final diff = scores[moi.index] - scores[moi.adversaire.index];
    if (!terminee) {
      return diff;
    }
    final gagnant = moteur.vainqueur(etat);
    if (gagnant == moi) {
      return 1000 + diff;
    }
    if (gagnant != null) {
      return -1000 + diff;
    }
    return diff; // match nul : pas de bonus de victoire
  }

  int _minimax(
    GameState etat,
    int profondeur,
    int alpha,
    int beta,
    Player moi,
  ) {
    if (profondeur == 0 || moteur.estTerminee(etat)) {
      return _evaluer(etat, moi);
    }
    final coups = moteur.coupsLegaux(etat);
    if (etat.courant == moi) {
      var meilleur = -_infini;
      for (final coup in coups) {
        final v = _minimax(
          moteur.jouer(etat, coup).etat,
          profondeur - 1,
          alpha,
          beta,
          moi,
        );
        meilleur = max(meilleur, v);
        alpha = max(alpha, meilleur);
        if (alpha >= beta) {
          break; // élagage
        }
      }
      return meilleur;
    }
    var pire = _infini;
    for (final coup in coups) {
      final v = _minimax(
        moteur.jouer(etat, coup).etat,
        profondeur - 1,
        alpha,
        beta,
        moi,
      );
      pire = min(pire, v);
      beta = min(beta, pire);
      if (alpha >= beta) {
        break; // élagage
      }
    }
    return pire;
  }
}
