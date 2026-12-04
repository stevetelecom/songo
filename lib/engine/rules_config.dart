/// Paramètres des règles du Songo.
/// Les valeurs par défaut sont les règles de référence du projet ;
/// elles peuvent être ajustées pour suivre l'énoncé de l'enseignant.
class RulesConfig {
  const RulesConfig({
    this.casesParCamp = 7,
    this.grainesInitiales = 5,
    this.seuilVictoire = 40,
    this.captureMin = 2,
    this.captureMax = 4,
    this.grandSemisSeuil = 13,
    this.capturePremiereCaseAdverse = false,
    this.annulerCaptureTotale = true,
    this.obligationNourrir = true,
    this.restrictionCase7 = true,
  });

  final int casesParCamp;
  final int grainesInitiales;
  final int seuilVictoire;

  /// Nombre de graines (après dépôt) qui rend une case capturable.
  final int captureMin;
  final int captureMax;

  /// Au-delà de ce nombre de graines, le semis fait un tour complet.
  final int grandSemisSeuil;

  /// Autoriser la capture quand le semis finit dans la première case adverse.
  final bool capturePremiereCaseAdverse;

  /// Annuler une capture qui viderait tout le camp adverse.
  final bool annulerCaptureTotale;

  /// Obliger à nourrir un adversaire qui n'a plus de graines.
  final bool obligationNourrir;

  /// Interdire de semer 1 ou 2 graines chez l'adversaire depuis la case 7.
  final bool restrictionCase7;

  int get totalCases => casesParCamp * 2;
}
