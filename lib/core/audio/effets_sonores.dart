import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Effets sonores courts de la partie.
///
/// [graine] imite une graine en bois qui tombe dans un bol en bois ;
/// il est joué à chaque déplacement de graine dans le grenier.
enum EffetSonore { semis, capture, fin, graine }

/// Contrat de lecture des sons, injectable dans les tests.
abstract class ServiceSons {
  Future<void> jouer(EffetSonore effet, {bool basse = false});
}

/// Lecteur d'effets embarqués dans `assets/sounds/`.
///
/// Les fichiers sont locaux : aucun accès réseau, l'application reste
/// utilisable en mode avion. Chaque effet possède son lecteur afin qu'un son
/// rapide (semis) ne coupe pas un son plus long (capture, fin de partie).
class EffetsSonores implements ServiceSons {
  final Map<EffetSonore, AudioPlayer> _lecteurs = <EffetSonore, AudioPlayer>{};

  /// Petit pool dédié aux graines : chaque saut de graine relance un clic
  /// sans couper le précédent, et les variantes évitent la répétition.
  final List<AudioPlayer> _poolGraines = <AudioPlayer>[];
  int _prochainGraines = 0;
  final Random _hasard = Random();

  static const int _taillePoolGraines = 4;

  static const Map<EffetSonore, List<String>> _fichiers =
      <EffetSonore, List<String>>{
        EffetSonore.semis: <String>['sounds/semis.wav'],
        EffetSonore.capture: <String>['sounds/capture.wav'],
        EffetSonore.fin: <String>['sounds/fin.wav'],
        EffetSonore.graine: <String>[
          'sounds/graine.wav',
          'sounds/graine2.wav',
          'sounds/graine3.wav',
        ],
      };

  static const Map<EffetSonore, List<String>> _fichiersBasse =
      <EffetSonore, List<String>>{
        EffetSonore.semis: <String>['sounds/semis_bas.wav'],
        EffetSonore.capture: <String>['sounds/capture_bas.wav'],
        EffetSonore.fin: <String>['sounds/fin_bas.wav'],
        EffetSonore.graine: <String>[
          'sounds/graine_bas.wav',
          'sounds/graine2_bas.wav',
          'sounds/graine3_bas.wav',
        ],
      };

  @override
  Future<void> jouer(EffetSonore effet, {bool basse = false}) async {
    try {
      final variantes = basse ? _fichiersBasse[effet]! : _fichiers[effet]!;
      final fichier = variantes[_hasard.nextInt(variantes.length)];
      if (effet == EffetSonore.graine) {
        await _jouerGraine(fichier);
        return;
      }
      final lecteur = _lecteurs.putIfAbsent(
        effet,
        () => AudioPlayer()..setReleaseMode(ReleaseMode.stop),
      );
      await lecteur.stop();
      await lecteur.play(AssetSource(fichier));
    } catch (_) {
      // Un appareil sans audio ne doit jamais bloquer le jeu.
    }
  }

  /// Joue un clic de graine sur le prochain lecteur libre du pool.
  Future<void> _jouerGraine(String fichier) async {
    while (_poolGraines.length < _taillePoolGraines) {
      _poolGraines.add(AudioPlayer()..setReleaseMode(ReleaseMode.stop));
    }
    final lecteur = _poolGraines[_prochainGraines % _poolGraines.length];
    _prochainGraines++;
    await lecteur.stop();
    await lecteur.play(AssetSource(fichier));
  }

  /// Libère les lecteurs natifs.
  Future<void> liberer() async {
    for (final lecteur in <AudioPlayer>[
      ..._lecteurs.values,
      ..._poolGraines,
    ]) {
      try {
        await lecteur.dispose();
      } catch (_) {
        // Ignoré : libération au mieux.
      }
    }
    _lecteurs.clear();
    _poolGraines.clear();
  }
}

/// Service partagé ; les tests le remplacent par une version muette.
final serviceSonsProvider = Provider<ServiceSons>((ref) {
  final service = EffetsSonores();
  ref.onDispose(() => unawaited(service.liberer()));
  return service;
});
