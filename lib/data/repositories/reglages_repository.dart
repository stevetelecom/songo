import 'package:shared_preferences/shared_preferences.dart';

import '../models/reglages.dart';

/// Stockage local des réglages sous la clé 'settings'.
class ReglagesRepository {
  ReglagesRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String cle = 'settings';

  Reglages charger() => Reglages.decode(_prefs.getString(cle));

  Future<void> sauvegarder(Reglages reglages) async {
    await _prefs.setString(cle, reglages.encode());
  }
}
