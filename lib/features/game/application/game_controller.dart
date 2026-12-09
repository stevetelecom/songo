import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/effets_sonores.dart';
import '../../../data/models/reglages.dart';
import '../../settings/application/settings_provider.dart';

import '../../../engine/game_state.dart';
import '../../../engine/rules_config.dart';
import '../../../engine/songo_ai.dart';
import '../../../engine/songo_engine.dart';
import '../application/ai_runner.dart';

/// Configuration et moteur partagés par toute l'application.
const RulesConfig configRegles = RulesConfig();
const SongoEngine moteurJeu = SongoEngine(configRegles);

/// Mode de partie.
enum Mode { solo, local }

/// État immuable affiché par l'interface.
class PartieUi {
  const PartieUi({
    required this.etat,
    required this.affichage,
    required this.mode,
    required this.niveau,
    required this.occupe,
    required this.caseActive,
    required this.captures,
    required this.fin,
    required this.scoresFinaux,
    this.enPause = false,
    this.demarree = false,
  });

  final GameState etat;
  final List<int> affichage;
  final Mode mode;
  final Niveau niveau;
  final bool occupe;
  final int caseActive;
  final List<int> captures;
  final bool fin;
  final List<int> scoresFinaux;
  final bool enPause;

  /// Vrai dès qu'une partie a été lancée, même si elle est en pause.
  final bool demarree;

  bool get tourIa => mode == Mode.solo && etat.courant == Player.nord;

  /// Vrai quand une partie commencée peut être reprise.
  bool get enCours => demarree && !fin;

  List<int> get jouables {
    if (occupe || fin || enPause || tourIa) {
      return const <int>[];
    }
    return moteurJeu.coupsLegaux(etat);
  }

  List<int> get scores => fin ? scoresFinaux : etat.greniers;

  PartieUi copyWith({
    GameState? etat,
    List<int>? affichage,
    Mode? mode,
    Niveau? niveau,
    bool? occupe,
    int? caseActive,
    List<int>? captures,
    bool? fin,
    List<int>? scoresFinaux,
    bool? enPause,
    bool? demarree,
  }) {
    return PartieUi(
      etat: etat ?? this.etat,
      affichage: affichage ?? this.affichage,
      mode: mode ?? this.mode,
      niveau: niveau ?? this.niveau,
      occupe: occupe ?? this.occupe,
      caseActive: caseActive ?? this.caseActive,
      captures: captures ?? this.captures,
      fin: fin ?? this.fin,
      scoresFinaux: scoresFinaux ?? this.scoresFinaux,
      enPause: enPause ?? this.enPause,
      demarree: demarree ?? this.demarree,
    );
  }
}

/// Contrôleur Riverpod d'une partie.
class PartieController extends Notifier<PartieUi> {
  int _generation = 0;

  @override
  PartieUi build() {
    final etat = GameState.initial(configRegles);
    return PartieUi(
      etat: etat,
      affichage: List<int>.of(etat.cases),
      mode: Mode.solo,
      niveau: Niveau.moyen,
      occupe: false,
      caseActive: -1,
      captures: const <int>[],
      fin: false,
      scoresFinaux: const <int>[0, 0],
    );
  }

  void nouvelle(Mode mode, Niveau niveau) {
    _generation++;
    final gen = _generation;
    final premier = Random().nextBool() ? Player.sud : Player.nord;
    final etat = GameState.initial(configRegles, premier: premier);
    state = PartieUi(
      etat: etat,
      affichage: List<int>.of(etat.cases),
      mode: mode,
      niveau: niveau,
      occupe: false,
      caseActive: -1,
      captures: const <int>[],
      fin: false,
      scoresFinaux: const <int>[0, 0],
      demarree: true,
    );
    if (state.tourIa) {
      unawaited(_lancerIa(gen));
    }
  }

  /// Met la partie en pause sans la perdre : rien ne bouge jusqu'à la reprise.
  void pause() {
    if (state.fin || state.enPause) {
      return;
    }
    state = state.copyWith(enPause: true);
  }

  /// Reprend la partie là où elle s'était arrêtée.
  void reprendre() {
    if (!state.enPause) {
      return;
    }
    state = state.copyWith(enPause: false);
  }

  void abandonner() {
    _generation++;
  }

  /// Suspend le fil d'exécution courant tant que la partie est en pause.
  Future<void> _attendreReprise(int gen) async {
    while (gen == _generation && state.enPause) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  void jouer(int depart) {
    final ui = state;
    if (ui.occupe || ui.fin || ui.enPause || ui.tourIa) {
      return;
    }
    if (!ui.jouables.contains(depart)) {
      return;
    }
    _feedbackCoup();
    unawaited(_executer(depart, _generation));
  }

  Reglages _reglagesActuels() {
    try {
      return ref.read(reglagesProvider);
    } catch (_) {
      return const Reglages();
    }
  }

  /// Joue un effet sonore embarqué si le réglage « Sons » est actif.
  void _jouerSon(EffetSonore effet, {bool basse = false}) {
    if (!_reglagesActuels().sons) {
      return;
    }
    try {
      final service = ref.read(serviceSonsProvider);
      unawaited(service.jouer(effet, basse: basse).catchError((Object _) {}));
    } catch (_) {
      // Aucun son disponible : le jeu continue.
    }
  }

  /// Déclenche une vibration si le réglage « Vibrations » est actif.
  void _vibrer(Future<void> Function() action) {
    if (!_reglagesActuels().vibrations) {
      return;
    }
    try {
      unawaited(action().catchError((Object _) {}));
    } catch (_) {
      // Certains appareils n'exposent pas le retour haptique.
    }
  }

  void _feedbackCoup() {
    _vibrer(HapticFeedback.lightImpact);
    _jouerSon(EffetSonore.semis);
  }

  void _feedbackCapture() {
    _vibrer(HapticFeedback.mediumImpact);
    _jouerSon(EffetSonore.capture, basse: _reglagesActuels().basse);
  }

  /// Chaque graine qui tombe dans le grenier fait un petit clic de bois.
  void _feedbackGraine() {
    _vibrer(HapticFeedback.selectionClick);
    _jouerSon(EffetSonore.graine, basse: _reglagesActuels().basse);
  }

  void _feedbackFin() {
    _vibrer(HapticFeedback.heavyImpact);
    _jouerSon(EffetSonore.fin, basse: _reglagesActuels().basse);
  }

  Future<void> _executer(int depart, int gen) async {
    if (gen != _generation) {
      return;
    }
    await _attendreReprise(gen);
    if (gen != _generation) {
      return;
    }
    final ui = state;
    final resultat = moteurJeu.jouer(ui.etat, depart);

    final aff = List<int>.of(ui.etat.cases);
    aff[depart] = 0;
    state = ui.copyWith(
      occupe: true,
      caseActive: depart,
      affichage: List<int>.of(aff),
      captures: const <int>[],
    );

    for (var k = 0; k < resultat.chemin.length; k++) {
      if (gen != _generation) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 130));
      await _attendreReprise(gen);
      if (gen != _generation) {
        return;
      }
      final idx = resultat.chemin[k];
      aff[idx]++;
      state = state.copyWith(
        affichage: List<int>.of(aff),
        caseActive: idx,
      );
      _feedbackGraine();
    }

    if (resultat.captures.isNotEmpty) {
      if (gen != _generation) {
        return;
      }
      state = state.copyWith(
        captures: List<int>.of(resultat.captures),
        caseActive: -1,
      );
      _feedbackCapture();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await _attendreReprise(gen);
      if (gen != _generation) {
        return;
      }
    }

    final etatFinal = resultat.etat;
    final fin = moteurJeu.estTerminee(etatFinal);
    if (fin) {
      _feedbackFin();
    }
    state = state.copyWith(
      etat: etatFinal,
      affichage: List<int>.of(etatFinal.cases),
      occupe: false,
      caseActive: -1,
      captures: const <int>[],
      fin: fin,
      scoresFinaux: moteurJeu.scoresFinaux(etatFinal),
    );

    if (!fin && state.tourIa) {
      unawaited(_lancerIa(gen));
    }
  }

  Future<void> _lancerIa(int gen) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await _attendreReprise(gen);
    if (gen != _generation) {
      return;
    }
    final ui = state;
    if (ui.fin || !ui.tourIa || ui.occupe) {
      return;
    }
    try {
      final coup = await choisirCoupAsync(configRegles, ui.etat, ui.niveau);
      if (gen != _generation) {
        return;
      }
      if (state.fin || state.occupe) {
        return;
      }
      await _executer(coup, gen);
    } catch (_) {
      // Pas d'action si l'IA échoue : la partie reste jouable à la main.
    }
  }
}

final partieProvider = NotifierProvider<PartieController, PartieUi>(
  PartieController.new,
);
