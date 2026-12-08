import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:songo/data/repositories/profil_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('les deux noms de joueurs sont stockés séparément', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final depot = ProfilRepository(prefs);

    await depot.sauvegarder('Awa');
    await depot.sauvegarderSecond('Koffi');

    // Chaque nom garde sa propre clé, sans écraser l'autre.
    expect(depot.charger(), 'Awa');
    expect(depot.chargerSecond(), 'Koffi');

    await depot.sauvegarderSecond('Moussa');
    expect(depot.charger(), 'Awa');
    expect(depot.chargerSecond(), 'Moussa');

    await depot.effacerSecond();
    expect(depot.charger(), 'Awa');
    expect(depot.chargerSecond(), '');
  });
}
