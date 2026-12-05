/// Erreurs possibles d'un nom de joueur (traduites par l'interface).
enum ErreurNom { vide, tropLong, caracteres }

/// Validation stricte des saisies utilisateur.
///
/// Aucun emoji, aucun caractère de contrôle, aucune balise HTML.
class ValidationEntree {
  ValidationEntree._();

  /// Nom de joueur : 1 à 20 caractères, lettres (y compris accentuées),
  /// espaces, apostrophes et tirets. Pas de chiffres ni de symboles.
  static final RegExp _nomJoueur = RegExp(
    r"^[A-Za-zÀ-ÿ][A-Za-zÀ-ÿ '\-]{0,19}$",
  );

  /// Retourne une erreur si la valeur est invalide, sinon null.
  static ErreurNom? validerNomJoueur(String? valeur) {
    final v = (valeur ?? '').trim();
    if (v.isEmpty) {
      return ErreurNom.vide;
    }
    if (v.length > 20) {
      return ErreurNom.tropLong;
    }
    if (!_nomJoueur.hasMatch(v)) {
      return ErreurNom.caracteres;
    }
    return null;
  }

  /// Nettoie une saisie : suppression des espaces superflus.
  static String nettoyer(String valeur) => valeur.trim();

  /// Filtre les caractères non autorisés d'un nom (pour saisie en direct).
  static String filtrerNomJoueur(String valeur) {
    final buffer = StringBuffer();
    for (final rune in valeur.runes) {
      final ch = String.fromCharCode(rune);
      if (RegExp(r"[A-Za-zÀ-ÿ '\-]").hasMatch(ch)) {
        buffer.write(ch);
      }
    }
    return buffer.toString();
  }
}
