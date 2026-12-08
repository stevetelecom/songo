import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/statistiques.dart';
import '../../../data/repositories/profil_repository.dart';
import '../../../data/repositories/statistiques_repository.dart';
import '../../settings/application/settings_provider.dart';

final profilRepositoryProvider = Provider<ProfilRepository>((ref) {
  return ProfilRepository(ref.watch(sharedPreferencesProvider));
});

final statistiquesRepositoryProvider = Provider<StatistiquesRepository>((ref) {
  return StatistiquesRepository(ref.watch(sharedPreferencesProvider));
});

class NomJoueurNotifier extends Notifier<String> {
  @override
  String build() {
    return ref.watch(profilRepositoryProvider).charger();
  }

  Future<void> definir(String nom) async {
    final propre = nom.trim();
    state = propre;
    await ref.read(profilRepositoryProvider).sauvegarder(propre);
  }

  Future<void> effacer() async {
    state = '';
    await ref.read(profilRepositoryProvider).effacer();
  }
}

final nomJoueurProvider = NotifierProvider<NomJoueurNotifier, String>(
  NomJoueurNotifier.new,
);

/// Nom du second joueur (mode deux joueurs), stocké localement.
class NomAdversaireNotifier extends Notifier<String> {
  @override
  String build() {
    return ref.watch(profilRepositoryProvider).chargerSecond();
  }

  Future<void> definir(String nom) async {
    final propre = nom.trim();
    state = propre;
    await ref.read(profilRepositoryProvider).sauvegarderSecond(propre);
  }
}

final nomAdversaireProvider = NotifierProvider<NomAdversaireNotifier, String>(
  NomAdversaireNotifier.new,
);

class StatistiquesNotifier extends Notifier<Statistiques> {
  @override
  Statistiques build() {
    return ref.watch(statistiquesRepositoryProvider).charger();
  }

  Future<void> enregistrerPartie({
    required bool victoire,
    required int grainesCapturees,
  }) async {
    state = state.copyWith(
      partiesJouees: state.partiesJouees + 1,
      victoires: state.victoires + (victoire ? 1 : 0),
      grainesCapturees: state.grainesCapturees + grainesCapturees,
    );
    await ref.read(statistiquesRepositoryProvider).sauvegarder(state);
  }

  Future<void> reinitialiser() async {
    state = const Statistiques();
    await ref.read(statistiquesRepositoryProvider).sauvegarder(state);
  }
}

final statistiquesProvider =
    NotifierProvider<StatistiquesNotifier, Statistiques>(
      StatistiquesNotifier.new,
    );
