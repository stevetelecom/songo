import 'package:flutter/foundation.dart';

import '../../../engine/game_state.dart';
import '../../../engine/rules_config.dart';
import '../../../engine/songo_ai.dart';
import '../../../engine/songo_engine.dart';

/// Données envoyées au calcul en arrière-plan.
class _Requete {
  const _Requete(this.config, this.etat, this.niveau);

  final RulesConfig config;
  final GameState etat;
  final Niveau niveau;
}

/// Exécuté hors du thread d'interface (fonction de premier niveau obligatoire).
int _calculer(_Requete r) =>
    SongoAI(SongoEngine(r.config)).choisirCoup(r.etat, r.niveau);

/// Demande un coup à l'IA sans bloquer l'interface (isolate sur mobile).
Future<int> choisirCoupAsync(
  RulesConfig config,
  GameState etat,
  Niveau niveau,
) {
  return compute(_calculer, _Requete(config, etat, niveau));
}
