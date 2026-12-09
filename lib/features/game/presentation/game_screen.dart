import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/textes.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validation.dart';
import '../../../core/widgets/graines_3d.dart';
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

    final nomLocal = ref.watch(nomJoueurProvider).trim();
    final nomSecond = ref.watch(nomAdversaireProvider).trim();
    final nomNord = solo
        ? '${t[Cle.ia]} (${_nomNiveau(ui.niveau, t)})'
        : (nomSecond.isEmpty ? t[Cle.joueurNord] : nomSecond);
    final nomSud = nomLocal.isEmpty
        ? (solo ? t[Cle.toi] : t[Cle.joueurSud])
        : nomLocal;

    return Scaffold(
      appBar: AppBar(
        title: Text(t[Cle.partie]),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: t[Cle.quitterPartie],
          onPressed: () {
            // Quitter l'écran met la partie en pause : elle reste reprenable.
            ref.read(partieProvider.notifier).pause();
            Navigator.of(context).pop();
          },
        ),
        actions: [
          IconButton(
            icon: Icon(ui.enPause ? Icons.play_arrow : Icons.pause),
            tooltip: ui.enPause ? t[Cle.reprendre] : t[Cle.pause],
            onPressed: () => ui.enPause
                ? ref.read(partieProvider.notifier).reprendre()
                : ref.read(partieProvider.notifier).pause(),
          ),
          IconButton(
            icon: const Icon(Icons.badge_outlined),
            tooltip: t[Cle.nomsJoueurs],
            onPressed: () => _editerNoms(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Graines 3D qui tombent en arrière-plan de toute la partie.
            const Positioned.fill(child: FondGraines3D()),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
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
                        _statut(ui, t, nomSud: nomSud, nomNord: nomNord),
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
            // Voile de pause : la partie est figée jusqu'à la reprise.
            if (ui.enPause)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.6),
                  child: Center(
                    child: Card(
                      margin: const EdgeInsets.all(24),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.pause_circle_outline,
                              size: 48,
                              color: AppColors.or,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              t[Cle.partieEnPause],
                              style: Theme.of(context).textTheme.titleLarge,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              onPressed: () => ref
                                  .read(partieProvider.notifier)
                                  .reprendre(),
                              icon: const Icon(Icons.play_arrow),
                              label: Text(t[Cle.reprendre]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Ouvre la fenêtre de saisie des noms de joueurs (stockés localement).
  Future<void> _editerNoms(BuildContext context, WidgetRef ref) async {
    final resultat = await showDialog<(String, String)>(
      context: context,
      builder: (ctx) => const _DialogueNoms(),
    );
    if (resultat == null) {
      return;
    }
    await ref.read(nomJoueurProvider.notifier).definir(resultat.$2);
    await ref.read(nomAdversaireProvider.notifier).definir(resultat.$1);
  }

  /// Nom traduit d'un niveau de difficulté.
  String _nomNiveau(Niveau niveau, Textes t) => switch (niveau) {
    Niveau.facile => t[Cle.facile],
    Niveau.moyen => t[Cle.moyen],
    Niveau.difficile => t[Cle.difficile],
  };

  String _statut(
    PartieUi ui,
    Textes t, {
    required String nomSud,
    required String nomNord,
  }) {
    if (ui.fin) {
      return t[Cle.partieTerminee];
    }
    if (ui.enPause) {
      return t[Cle.partieEnPause];
    }
    if (ui.mode == Mode.solo) {
      return ui.tourIa ? t[Cle.iaReflechit] : t[Cle.aToiDeJouer];
    }
    // Le tour est annoncé avec le nom enregistré du joueur concerné.
    final nom = ui.etat.courant == Player.sud ? nomSud : nomNord;
    return t.format(Cle.auTourDe, {'nom': nom});
  }

  /// Gère un appui sur une case : joue le coup ou explique pourquoi c'est refusé.
  void _toucher(BuildContext context, WidgetRef ref, int i) {
    final ui = ref.read(partieProvider);
    if (ui.occupe || ui.fin || ui.enPause || ui.tourIa) {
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
      ref
          .read(statistiquesProvider.notifier)
          .enregistrerPartie(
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
      titre = gagnant == Player.sud ? t[Cle.victoireSud] : t[Cle.victoireNord];
    }
    final s = ui.scoresFinaux;
    final reglages = ref.read(reglagesProvider);
    // Les notifications reprennent les noms enregistrés par les joueurs.
    final nomLocal = ref.read(nomJoueurProvider).trim();
    final nomSecond = ref.read(nomAdversaireProvider).trim();
    final nomSudNotif = nomLocal.isEmpty
        ? (ui.mode == Mode.solo ? t[Cle.toi] : t[Cle.joueurSud])
        : nomLocal;
    final nomNordNotif = ui.mode == Mode.solo
        ? '${t[Cle.ia]} (${_nomNiveau(ui.niveau, t)})'
        : (nomSecond.isEmpty ? t[Cle.joueurNord] : nomSecond);
    final String titreNotification;
    if (gagnant == null) {
      titreNotification = t[Cle.matchNul];
    } else if (gagnant == Player.sud) {
      titreNotification = nomLocal.isEmpty
          ? t[Cle.victoire]
          : t.format(Cle.victoireDe, {'nom': nomSudNotif});
    } else {
      titreNotification = ui.mode == Mode.solo
          ? t.format(Cle.defaiteFace, {'nom': nomNordNotif})
          : t.format(Cle.victoireDe, {'nom': nomNordNotif});
    }
    unawaited(
      ServiceNotifications.notifierFinDePartie(
        notificationsActives: reglages.notifications,
        titre: titreNotification,
        corps: t.format(Cle.notifCorps, {
          'sudNom': nomSudNotif,
          'sud': '${s[0]}',
          'nordNom': nomNordNotif,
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
          t.format(Cle.scoreFinal, {'sud': '${s[0]}', 'nord': '${s[1]}'}),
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
            Flexible(
              child: Text(
                nom,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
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

/// Fenêtre de saisie des noms de joueurs, stockés dans les préférences.
class _DialogueNoms extends ConsumerStatefulWidget {
  const _DialogueNoms();

  @override
  ConsumerState<_DialogueNoms> createState() => _DialogueNomsState();
}

class _DialogueNomsState extends ConsumerState<_DialogueNoms> {
  late final TextEditingController _nord;
  late final TextEditingController _sud;
  ErreurNom? _erreurNord;
  ErreurNom? _erreurSud;

  @override
  void initState() {
    super.initState();
    _nord = TextEditingController(text: ref.read(nomAdversaireProvider));
    _sud = TextEditingController(text: ref.read(nomJoueurProvider));
  }

  @override
  void dispose() {
    _nord.dispose();
    _sud.dispose();
    super.dispose();
  }

  String _message(ErreurNom erreur, Textes t) => switch (erreur) {
    ErreurNom.vide => t[Cle.nomObligatoire],
    ErreurNom.tropLong => t[Cle.nomMax20],
    ErreurNom.caracteres => t[Cle.nomCaracteres],
  };

  void _enregistrer(Textes t) {
    // Les deux noms sont facultatifs : vide = nom par défaut.
    final nord = _nord.text.trim();
    final sud = _sud.text.trim();
    final eNord = nord.isEmpty ? null : ValidationEntree.validerNomJoueur(nord);
    final eSud = sud.isEmpty ? null : ValidationEntree.validerNomJoueur(sud);
    setState(() {
      _erreurNord = eNord;
      _erreurSud = eSud;
    });
    if (eNord != null || eSud != null) {
      return;
    }
    Navigator.of(context).pop((nord, sud));
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(textesProvider);
    return AlertDialog(
      title: Text(t[Cle.nomsJoueurs]),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nord,
              maxLength: 20,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: t[Cle.nomSecond],
                errorText: _erreurNord == null
                    ? null
                    : _message(_erreurNord!, t),
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) {
                final filtre = ValidationEntree.filtrerNomJoueur(v);
                if (filtre != v) {
                  _nord.value = TextEditingValue(
                    text: filtre,
                    selection: TextSelection.collapsed(offset: filtre.length),
                  );
                }
                setState(() => _erreurNord = null);
              },
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _sud,
              maxLength: 20,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: t[Cle.nomDuJoueur],
                errorText: _erreurSud == null ? null : _message(_erreurSud!, t),
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) {
                final filtre = ValidationEntree.filtrerNomJoueur(v);
                if (filtre != v) {
                  _sud.value = TextEditingValue(
                    text: filtre,
                    selection: TextSelection.collapsed(offset: filtre.length),
                  );
                }
                setState(() => _erreurSud = null);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t[Cle.annuler]),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(110, 44)),
          onPressed: () => _enregistrer(t),
          child: Text(t[Cle.enregistrer]),
        ),
      ],
    );
  }
}
