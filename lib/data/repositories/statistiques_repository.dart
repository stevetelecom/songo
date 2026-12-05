import 'package:shared_preferences/shared_preferences.dart';

import '../models/statistiques.dart';

/// Stockage local des statistiques sous la clé 'stats'.
class StatistiquesRepository {
  StatistiquesRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String cle = 'stats';

  Statistiques charger() => Statistiques.decode(_prefs.getString(cle));

  Future<void> sauvegarder(Statistiques stats) async {
    await _prefs.setString(cle, stats.encode());
  }
}
