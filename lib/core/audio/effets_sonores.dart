import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Effets sonores courts de la partie.
enum EffetSonore { semis, capture, fin }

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

  static const Map<EffetSonore, String> _fichiers = <EffetSonore, String>{
    EffetSonore.semis: 'sounds/semis.wav',
    EffetSonore.capture: 'sounds/capture.wav',
    EffetSonore.fin: 'sounds/fin.wav',
  };

  static const Map<EffetSonore, String> _fichiersBasse = <EffetSonore, String>{
    EffetSonore.semis: 'sounds/semis_bas.wav',
    EffetSonore.capture: 'sounds/capture_bas.wav',
    EffetSonore.fin: 'sounds/fin_bas.wav',
  };

  @override
  Future<void> jouer(EffetSonore effet, {bool basse = false}) async {
    try {
      final lecteur = _lecteurs.putIfAbsent(
        effet,
        () => AudioPlayer()..setReleaseMode(ReleaseMode.stop),
      );
      await lecteur.stop();
      final fichier = basse ? _fichiersBasse[effet]! : _fichiers[effet]!;
      await lecteur.play(AssetSource(fichier));
    } catch (_) {
      // Un appareil sans audio ne doit jamais bloquer le jeu.
    }
  }

  /// Libère les lecteurs natifs.
  Future<void> liberer() async {
    for (final lecteur in _lecteurs.values) {
      try {
        await lecteur.dispose();
      } catch (_) {
        // Ignoré : libération au mieux.
      }
    }
    _lecteurs.clear();
  }
}

/// Service partagé ; les tests le remplacent par une version muette.
final serviceSonsProvider = Provider<ServiceSons>((ref) {
  final service = EffetsSonores();
  ref.onDispose(() => unawaited(service.liberer()));
  return service;
});
