import 'package:shared_preferences/shared_preferences.dart';

/// Stockage local du nom de joueur sous la clé 'player'.
class ProfilRepository {
  ProfilRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String cle = 'player';

  String charger() => _prefs.getString(cle) ?? '';

  Future<void> sauvegarder(String nom) async {
    await _prefs.setString(cle, nom);
  }

  Future<void> effacer() async {
    await _prefs.remove(cle);
  }
}
