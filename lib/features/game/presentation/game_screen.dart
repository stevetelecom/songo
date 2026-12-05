import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/textes.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../engine/game_state.dart';
import '../../../engine/songo_ai.dart';
import '../../profile/application/profile_provider.dart';
import '../../settings/application/settings_provider.dart';
import '../application/game_controller.dart';
import 'plateau.dart';

/// Écran de partie : bandeaux des joueurs, plateau, statut et actions.
class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(partieProvider);
    final t = ref.watch(textesProvider);
    final solo = ui.mode == Mode.solo;

    // Fenêtre de fin de partie, affichée une seule fois.
    ref.listen<bool>(partieProvider.select((s) => s.fin), (avant, fin) {
      if (fin) {
        _afficherFin(context, ref);
      }
    });

    final nomNord = solo
        ? '${t[Cle.ia]} (${_nomNiveau(ui.niveau, t)})'
        : t[Cle.joueurNord];
    final nomSud = solo ? t[Cle.toi] : t[Cle.joueurSud];

    return Scaffold(
      appBar: AppBar(
        title: Text(t[Cle.partie]),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: t[Cle.quitterPartie],
          onPressed: () {
            ref.read(partieProvider.notifier).abandonner();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _Bandeau(
                    nom: nomNord,
                    icone: solo ? Icons.smart_toy : Icons.person,
                    score: ui.scores[1],
                    seuil: configRegles.seuilVictoire,
                  ),
                  const SizedBox(height: 10),
                  Plateau(ui: ui, onTap: (i) => _toucher(context, ref, i)),
                  const SizedBox(height: 10),
                  _Bandeau(
                    nom: nomSud,
                    icone: Icons.person,
                    score: ui.scores[0],
                    seuil: configRegles.seuilVictoire,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _statut(ui, t),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: () => ref
                              .read(partieProvider.notifier)
                              .nouvelle(ui.mode, ui.niveau),
                          icon: const Icon(Icons.restart_alt),
                          label: Text(t[Cle.recommencer]),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Nom traduit d'un niveau de difficulté.
  String _nomNiveau(Niveau niveau, Textes t) => switch (niveau) {
    Niveau.facile => t[Cle.facile],
    Niveau.moyen => t[Cle.moyen],
    Niveau.difficile => t[Cle.difficile],
  };

  String _statut(PartieUi ui, Textes t) {
    if (ui.fin) {
      return t[Cle.partieTerminee];
    }
    if (ui.mode == Mode.solo) {
      return ui.tourIa ? t[Cle.iaReflechit] : t[Cle.aToiDeJouer];
    }
    return ui.etat.courant == Player.sud ? t[Cle.tourSud] : t[Cle.tourNord];
  }

  /// Gère un appui sur une case : joue le coup ou explique pourquoi c'est refusé.
  void _toucher(BuildContext context, WidgetRef ref, int i) {
    final ui = ref.read(partieProvider);
    if (ui.occupe || ui.fin || ui.tourIa) {
      return;
    }
    if (ui.jouables.contains(i)) {
      ref.read(partieProvider.notifier).jouer(i);
      return;
    }
    final t = ref.read(textesProvider);
    final String message;
    if (!moteurJeu.appartient(ui.etat.courant, i)) {
      message = t[Cle.pasTonCamp];
    } else if (ui.etat.cases[i] == 0) {
      message = t[Cle.caseVide];
    } else {
      message = t[Cle.coupInterdit];
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.block, color: AppColors.foret),
              const SizedBox(width: 8),
              Text(message),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.creme,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _afficherFin(BuildContext context, WidgetRef ref) {
    final ui = ref.read(partieProvider);
    final gagnant = moteurJeu.vainqueur(ui.etat);
    unawaited(
      ref.read(statistiquesProvider.notifier).enregistrerPartie(
            victoire: gagnant == Player.sud,
            grainesCapturees: ui.scoresFinaux[0],
          ),
    );
    final t = ref.read(textesProvider);
    final String titre;
    if (gagnant == null) {
      titre = t[Cle.matchNul];
    } else if (ui.mode == Mode.solo) {
      titre = gagnant == Player.sud ? t[Cle.victoire] : t[Cle.defaite];
    } else {
      titre =
          gagnant == Player.sud ? t[Cle.victoireSud] : t[Cle.victoireNord];
    }
    final s = ui.scoresFinaux;
    final reglages = ref.read(reglagesProvider);
    unawaited(
      ServiceNotifications.notifierFinDePartie(
        notificationsActives: reglages.notifications,
        titre: titre,
        corps: t.format(Cle.scoreFinal, {
          'sud': '${s[0]}',
          'nord': '${s[1]}',
        }),
      ),
    );
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(titre),
        content: Text(
          t.format(Cle.scoreFinal, {
            'sud': '${s[0]}',
            'nord': '${s[1]}',
          }),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: Text(t[Cle.menu]),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(110, 44)),
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(partieProvider.notifier).nouvelle(ui.mode, ui.niveau);
            },
            child: Text(t[Cle.rejouer]),
          ),
        ],
      ),
    );
  }
}

/// Bandeau d'un joueur : nom, score et progression vers le seuil de victoire.
class _Bandeau extends StatelessWidget {
  const _Bandeau({
    required this.nom,
    required this.icone,
    required this.score,
    required this.seuil,
  });

  final String nom;
  final IconData icone;
  final int score;
  final int seuil;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icone, color: AppColors.or),
            const SizedBox(width: 8),
            Text(nom, style: const TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(
              '$score / $seuil',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (score / seuil).clamp(0.0, 1.0),
            minHeight: 6,
            color: AppColors.or,
            backgroundColor: Colors.white12,
          ),
        ),
      ],
    );
  }
}
