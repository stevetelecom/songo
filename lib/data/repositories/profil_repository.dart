import 'package:shared_preferences/shared_preferences.dart';

/// Stockage local du nom de joueur sous la clé 'player'.
class ProfilRepository {
  ProfilRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String cle = 'player';
  static const String cleSecond = 'player2';

  String charger() => _prefs.getString(cle) ?? '';

  /// Nom du second joueur (mode deux joueurs).
  String chargerSecond() => _prefs.getString(cleSecond) ?? '';

  Future<void> sauvegarder(String nom) async {
    await _prefs.setString(cle, nom);
  }

  Future<void> sauvegarderSecond(String nom) async {
    await _prefs.setString(cleSecond, nom);
  }

  Future<void> effacer() async {
    await _prefs.remove(cle);
  }

  Future<void> effacerSecond() async {
    await _prefs.remove(cleSecond);
  }
}
