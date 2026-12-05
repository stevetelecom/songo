import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/notifications/notification_service.dart';
import '../../../data/models/reglages.dart';
import '../../../data/repositories/reglages_repository.dart';

/// Fournit l'instance SharedPreferences injectée au démarrage.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw StateError('sharedPreferencesProvider non initialisé');
});

final reglagesRepositoryProvider = Provider<ReglagesRepository>((ref) {
  return ReglagesRepository(ref.watch(sharedPreferencesProvider));
});

class ReglagesNotifier extends Notifier<Reglages> {
  @override
  Reglages build() {
    return ref.watch(reglagesRepositoryProvider).charger();
  }

  Future<void> setSons(bool valeur) async {
    state = state.copyWith(sons: valeur);
    await ref.read(reglagesRepositoryProvider).sauvegarder(state);
  }

  Future<void> setVibrations(bool valeur) async {
    state = state.copyWith(vibrations: valeur);
    await ref.read(reglagesRepositoryProvider).sauvegarder(state);
  }

  Future<void> setLangue(String langue) async {
    state = state.copyWith(langue: langue);
    await ref.read(reglagesRepositoryProvider).sauvegarder(state);
  }

  Future<void> setThemeSombre(bool valeur) async {
    state = state.copyWith(themeSombre: valeur);
    await ref.read(reglagesRepositoryProvider).sauvegarder(state);
  }

  Future<void> setNotifications(bool valeur) async {
    if (valeur) {
      // Demande la permission système avant d'activer.
      final accorde = await ServiceNotifications.demanderPermission();
      if (!accorde) {
        // L'utilisateur a refusé : on ne change pas le réglage.
        return;
      }
    }
    state = state.copyWith(notifications: valeur);
    await ref.read(reglagesRepositoryProvider).sauvegarder(state);
  }

  Future<void> setBasse(bool valeur) async {
    state = state.copyWith(basse: valeur);
    await ref.read(reglagesRepositoryProvider).sauvegarder(state);
  }
}

final reglagesProvider =
    NotifierProvider<ReglagesNotifier, Reglages>(ReglagesNotifier.new);
