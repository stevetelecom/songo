import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:songo/core/audio/effets_sonores.dart';
import 'package:songo/core/theme/app_colors.dart';
import 'package:songo/engine/game_state.dart';
import 'package:songo/engine/songo_ai.dart';
import 'package:songo/features/game/application/game_controller.dart';
import 'package:songo/features/game/presentation/game_screen.dart';
import 'package:songo/features/game/presentation/plateau.dart';
import 'package:songo/features/settings/application/settings_provider.dart';

/// Service de sons muet : aucun accès au moteur audio pendant les tests.
class _SonsMuets implements ServiceSons {
  @override
  Future<void> jouer(EffetSonore effet, {bool basse = false}) async {}
}

/// État de partie construit pour les tests, sans IA ni aléatoire.
PartieUi _ui({List<int>? captures, Mode mode = Mode.local}) {
  final etat = GameState.initial(configRegles, premier: Player.sud);
  return PartieUi(
    etat: etat,
    affichage: List<int>.of(etat.cases),
    mode: mode,
    niveau: Niveau.moyen,
    occupe: false,
    caseActive: -1,
    captures: captures ?? const <int>[],
    fin: false,
    scoresFinaux: const <int>[0, 0],
  );
}

class _PartieTest extends PartieController {
  _PartieTest(this.initial);

  final PartieUi initial;

  @override
  PartieUi build() => initial;

  /// Force une fin de partie (Sud a 40 graines) pour tester la fenêtre.
  void terminer() {
    final etat = GameState(
      cases: List<int>.filled(14, 0),
      greniers: const <int>[40, 30],
      courant: Player.nord,
    );
    state = state.copyWith(
      etat: etat,
      affichage: List<int>.filled(14, 0),
      fin: true,
      scoresFinaux: const <int>[40, 30],
    );
  }
}

Future<ProviderContainer> _pomper(
  WidgetTester tester, {
  required PartieUi initial,
  Map<String, Object> valeursInitiales = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(valeursInitiales);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      serviceSonsProvider.overrideWithValue(_SonsMuets()),
      partieProvider.overrideWith(() => _PartieTest(initial)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: const GameScreen()),
    ),
  );
  // Le halo de graines 3D anime en continu : pas de pumpAndSettle.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('un coup hors de son camp est refusé avec un message', (
    tester,
  ) async {
    await _pomper(tester, initial: _ui());

    await tester.tap(find.byKey(const Key('case-7')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Ce n’est pas ton camp'), findsOneWidget);
  });

  testWidgets('le tour est annoncé avec le nom du joueur enregistré', (
    tester,
  ) async {
    await _pomper(
      tester,
      initial: _ui(),
      valeursInitiales: const <String, Object>{
        'player': 'Awa',
        'player2': 'Koffi',
      },
    );

    // Le Sud commence : son nom enregistré remplace « Au tour du Sud ».
    expect(find.text('Au tour de Awa'), findsOneWidget);
  });

  testWidgets('une capture est visible sur le plateau', (tester) async {
    await _pomper(tester, initial: _ui(captures: const <int>[8]));

    final caseCapturee = tester.widget<CasePlateau>(
      find.byKey(const Key('case-8')),
    );
    expect(caseCapturee.capturee, isTrue);

    final decoration =
        tester
                .widget<AnimatedContainer>(
                  find.descendant(
                    of: find.byKey(const Key('case-8')),
                    matching: find.byType(AnimatedContainer),
                  ),
                )
                .decoration
            as BoxDecoration;
    expect(decoration.border!.top.color, AppColors.terre);
  });

  testWidgets('la fin de partie ouvre la fenêtre de résultat', (tester) async {
    final container = await _pomper(tester, initial: _ui());

    (container.read(partieProvider.notifier) as _PartieTest).terminer();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Victoire du Sud'), findsOneWidget);
    expect(find.text('Sud 40 graines, Nord 30 graines.'), findsOneWidget);
    expect(find.text('Rejouer'), findsOneWidget);
  });
}
