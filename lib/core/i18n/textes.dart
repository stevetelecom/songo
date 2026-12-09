import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/application/settings_provider.dart';

/// Clés de traduction de l'interface.
enum Cle {
  // Navigation
  accueil,
  jouer,
  tutoriel,
  regles,
  profil,
  // Accueil
  sousTitre,
  modeDeJeu,
  solo,
  deuxJoueurs,
  niveauIa,
  facile,
  moyen,
  difficile,
  commencer,
  // Partie
  partie,
  quitterPartie,
  recommencer,
  pause,
  reprendre,
  partieEnPause,
  continuerPartie,
  ia,
  joueurNord,
  joueurSud,
  toi,
  aToiDeJouer,
  iaReflechit,
  tourSud,
  tourNord,
  auTourDe,
  partieTerminee,
  pasTonCamp,
  caseVide,
  coupInterdit,
  victoire,
  defaite,
  victoireSud,
  victoireNord,
  matchNul,
  menu,
  rejouer,
  scoreFinal,
  victoireDe,
  defaiteFace,
  notifCorps,
  // Profil et paramètres
  nomDuJoueur,
  tonPrenom,
  enregistrer,
  nomEnregistre,
  statistiques,
  partiesJouees,
  victoires,
  grainesCapturees,
  reinitialiserStats,
  parametres,
  sons,
  vibrations,
  langue,
  francais,
  anglais,
  theme,
  themeSombre,
  notifications,
  basses,
  nomsJoueurs,
  nomSecond,
  annuler,
  // Règles
  reglesTitre,
  reglesSousTitre,
  materielTitre,
  materielContenu,
  tourTitre,
  tourContenu,
  grandeCaseTitre,
  grandeCaseContenu,
  prisesTitre,
  prisesContenu,
  solidariteTitre,
  solidariteContenu,
  interditsTitre,
  interditsContenu,
  finTitre,
  finContenu,
  // Tutoriel
  tutorielTitre,
  etapeSur,
  precedent,
  suivant,
  recommencerTutoriel,
  plateauTitre,
  plateauTexte,
  semisTitre,
  semisTexte,
  captureTitre,
  captureTexte,
  victoireTitre,
  victoireTexte,
  // Validation
  nomObligatoire,
  nomMax20,
  nomCaracteres,
  // Plateau
  caseGraines,
}

/// Textes de l'interface dans une langue donnée.
class Textes {
  const Textes(this._valeurs);

  final Map<Cle, String> _valeurs;

  String operator [](Cle cle) => _valeurs[cle] ?? cle.name;

  /// Remplace les jetons `{nom}` d'un texte par les valeurs fournies.
  String format(Cle cle, Map<String, String> valeurs) {
    var texte = this[cle];
    valeurs.forEach((jeton, valeur) {
      texte = texte.replaceAll('{$jeton}', valeur);
    });
    return texte;
  }
}

const Textes textesFr = Textes(<Cle, String>{
  Cle.accueil: 'Accueil',
  Cle.jouer: 'Jouer',
  Cle.tutoriel: 'Tutoriel',
  Cle.regles: 'Règles',
  Cle.profil: 'Profil',
  Cle.sousTitre: 'Le jeu des graines, dans ta poche',
  Cle.modeDeJeu: 'Mode de jeu',
  Cle.solo: 'Solo',
  Cle.deuxJoueurs: 'Deux joueurs',
  Cle.niveauIa: 'Niveau de l’IA',
  Cle.facile: 'Facile',
  Cle.moyen: 'Moyen',
  Cle.difficile: 'Difficile',
  Cle.commencer: 'Commencer la partie',
  Cle.partie: 'Partie',
  Cle.quitterPartie: 'Quitter la partie',
  Cle.recommencer: 'Recommencer',
  Cle.pause: 'Pause',
  Cle.reprendre: 'Reprendre',
  Cle.partieEnPause: 'Partie en pause',
  Cle.continuerPartie: 'Continuer la partie',
  Cle.ia: 'IA',
  Cle.joueurNord: 'Joueur Nord',
  Cle.joueurSud: 'Joueur Sud',
  Cle.toi: 'Toi',
  Cle.aToiDeJouer: 'À toi de jouer',
  Cle.iaReflechit: 'L’IA réfléchit…',
  Cle.tourSud: 'Au tour du Sud',
  Cle.tourNord: 'Au tour du Nord',
  Cle.auTourDe: 'Au tour de {nom}',
  Cle.partieTerminee: 'Partie terminée',
  Cle.pasTonCamp: 'Ce n’est pas ton camp',
  Cle.caseVide: 'Case vide',
  Cle.coupInterdit: 'Coup interdit par les règles',
  Cle.victoire: 'Victoire',
  Cle.defaite: 'Défaite',
  Cle.victoireSud: 'Victoire du Sud',
  Cle.victoireNord: 'Victoire du Nord',
  Cle.matchNul: 'Match nul',
  Cle.menu: 'Menu',
  Cle.rejouer: 'Rejouer',
  Cle.scoreFinal: 'Sud {sud} graines, Nord {nord} graines.',
  Cle.victoireDe: 'Victoire de {nom}',
  Cle.defaiteFace: 'Défaite face à {nom}',
  Cle.notifCorps: '{sudNom} : {sud} graines, {nordNom} : {nord} graines.',
  Cle.nomDuJoueur: 'Nom du joueur',
  Cle.tonPrenom: 'Ton prénom',
  Cle.enregistrer: 'Enregistrer',
  Cle.nomEnregistre: 'Nom enregistré',
  Cle.statistiques: 'Statistiques',
  Cle.partiesJouees: 'Parties jouées',
  Cle.victoires: 'Victoires',
  Cle.grainesCapturees: 'Graines capturées',
  Cle.reinitialiserStats: 'Réinitialiser les statistiques',
  Cle.parametres: 'Paramètres',
  Cle.sons: 'Sons',
  Cle.vibrations: 'Vibrations',
  Cle.langue: 'Langue',
  Cle.theme: 'Thème',
  Cle.themeSombre: 'Sombre',
  Cle.notifications: 'Notifications',
  Cle.basses: 'Basses',
  Cle.nomsJoueurs: 'Noms des joueurs',
  Cle.nomSecond: 'Nom du second joueur',
  Cle.annuler: 'Annuler',
  Cle.francais: 'Français',
  Cle.anglais: 'English',
  Cle.reglesTitre: 'Règles du Songo',
  Cle.reglesSousTitre: 'Règles de référence du projet, disponibles hors-ligne.',
  Cle.materielTitre: 'Matériel et plateau',
  Cle.materielContenu:
      'Deux joueurs, NORD et SUD. Chacun possède un camp de 7 cases, avec '
      '5 graines par case au départ, soit 70 graines au total. Chaque joueur '
      'a un grenier pour ses captures. Face à son camp, sa case 7 est à sa '
      'gauche et sa case 1 à sa droite.',
  Cle.tourTitre: 'Déroulement d’un tour',
  Cle.tourContenu:
      'Le joueur choisit une case non vide de son camp, ramasse toutes ses '
      'graines et les dépose une à une, sans sauter de case. Dans son camp il '
      'avance de droite à gauche ; dans le camp adverse de gauche à droite. '
      'Circuit : S1 → S2 → … → S7 → N1 → … → N7 → S1.',
  Cle.grandeCaseTitre: 'Grande case (14 graines ou plus)',
  Cle.grandeCaseContenu:
      'Le joueur fait un tour complet du plateau (13 graines) sans remplir sa '
      'case de départ, puis distribue le reste uniquement dans le camp adverse '
      'à partir de sa case 1, en bouclant si nécessaire.',
  Cle.prisesTitre: 'Prises',
  Cle.prisesContenu:
      'Si la dernière graine tombe dans une case adverse (sauf la case 1) '
      'contenant 2 à 4 graines après dépôt, le joueur récolte cette case, puis '
      'les cases précédentes du camp adverse contenant 2 à 4 graines. Arrivée '
      'sur la case 1 adverse : aucune prise après un semis simple ; après un '
      'tour complet, seule la dernière graine est récoltée. La case 1 peut être '
      'prise dans une chaîne.',
  Cle.solidariteTitre: 'Solidarité',
  Cle.solidariteContenu:
      'Quand toutes les cases de l’adversaire sont vides, le joueur doit lui '
      'apporter au moins 7 graines en un coup. Si c’est impossible, il joue le '
      'coup qui en apporte le maximum. Si aucun coup n’atteint le camp adverse, '
      'la partie s’arrête.',
  Cle.interditsTitre: 'Interdits',
  Cle.interditsContenu:
      'Une capture qui viderait complètement le camp adverse est annulée. Il '
      'est interdit de semer 1 ou 2 graines chez l’adversaire depuis sa case 7 ; '
      'si le joueur y est contraint, ces graines reviennent à l’adversaire. Une '
      'case 7 à 3 graines ou plus est libre.',
  Cle.finTitre: 'Fin de partie et résultat',
  Cle.finContenu:
      'La partie s’arrête dès qu’un joueur atteint 40 graines, s’il reste moins '
      'de 10 graines sur le plateau, si la solidarité est impossible ou après '
      '100 coups sans capture. Les graines restantes reviennent au propriétaire '
      'de leur camp. Aucun joueur ne dépassant 39 graines, la partie est nulle '
      '(par exemple 38 à 32).',
  Cle.tutorielTitre: 'Tutoriel',
  Cle.etapeSur: 'Étape {etape} sur {total}',
  Cle.precedent: 'Précédent',
  Cle.suivant: 'Suivant',
  Cle.recommencerTutoriel: 'Recommencer le tutoriel',
  Cle.plateauTitre: 'Le plateau',
  Cle.plateauTexte:
      'Le Songo se joue à deux sur un plateau de 14 cases, 7 par joueur, '
      'chacune contenant 5 graines au départ. Chaque joueur possède un grenier '
      'pour ses captures.',
  Cle.semisTitre: 'Le semis',
  Cle.semisTexte:
      'À son tour, le joueur vide une de ses cases non vides et sème les '
      'graines une par une, sans sauter de case. Dans son camp il avance de '
      'droite à gauche, dans le camp adverse de gauche à droite : '
      'S1 → … → S7 → N1 → … → N7 → S1.',
  Cle.captureTitre: 'La capture',
  Cle.captureTexte:
      'Si la dernière graine tombe dans une case adverse contenant 2 à 4 '
      'graines, le joueur capture cette case et les cases adverses précédentes '
      'contenant 2 à 4 graines. La case 1 adverse n’est prise qu’en chaîne ou '
      'après un tour complet (1 graine).',
  Cle.victoireTitre: 'La victoire',
  Cle.victoireTexte:
      'La partie s’arrête à 40 graines capturées, s’il reste moins de 10 graines '
      'sur le plateau, si la solidarité est impossible ou après 100 coups sans '
      'capture. Les graines restantes reviennent au propriétaire de leur camp ; '
      'sans joueur à 40, la partie est nulle.',
  Cle.nomObligatoire: 'Le nom est obligatoire',
  Cle.nomMax20: '20 caractères maximum',
  Cle.nomCaracteres: 'Lettres, espaces, apostrophes et tirets uniquement',
  Cle.caseGraines: 'Case {case}, {graines} graines',
});

const Textes textesEn = Textes(<Cle, String>{
  Cle.accueil: 'Home',
  Cle.jouer: 'Play',
  Cle.tutoriel: 'Tutorial',
  Cle.regles: 'Rules',
  Cle.profil: 'Profile',
  Cle.sousTitre: 'The seed game, in your pocket',
  Cle.modeDeJeu: 'Game mode',
  Cle.solo: 'Solo',
  Cle.deuxJoueurs: 'Two players',
  Cle.niveauIa: 'AI level',
  Cle.facile: 'Easy',
  Cle.moyen: 'Medium',
  Cle.difficile: 'Hard',
  Cle.commencer: 'Start game',
  Cle.partie: 'Game',
  Cle.quitterPartie: 'Leave game',
  Cle.recommencer: 'Restart',
  Cle.pause: 'Pause',
  Cle.reprendre: 'Resume',
  Cle.partieEnPause: 'Game paused',
  Cle.continuerPartie: 'Continue game',
  Cle.ia: 'AI',
  Cle.joueurNord: 'North player',
  Cle.joueurSud: 'South player',
  Cle.toi: 'You',
  Cle.aToiDeJouer: 'Your turn',
  Cle.iaReflechit: 'The AI is thinking…',
  Cle.tourSud: 'South to play',
  Cle.tourNord: 'North to play',
  Cle.auTourDe: '{nom}’s turn',
  Cle.partieTerminee: 'Game over',
  Cle.pasTonCamp: 'That is not your side',
  Cle.caseVide: 'Empty pit',
  Cle.coupInterdit: 'Move forbidden by the rules',
  Cle.victoire: 'Victory',
  Cle.defaite: 'Defeat',
  Cle.victoireSud: 'South wins',
  Cle.victoireNord: 'North wins',
  Cle.matchNul: 'Draw',
  Cle.menu: 'Menu',
  Cle.rejouer: 'Play again',
  Cle.scoreFinal: 'South {sud} seeds, North {nord} seeds.',
  Cle.victoireDe: '{nom} wins',
  Cle.defaiteFace: 'Defeat against {nom}',
  Cle.notifCorps: '{sudNom}: {sud} seeds, {nordNom}: {nord} seeds.',
  Cle.nomDuJoueur: 'Player name',
  Cle.tonPrenom: 'Your first name',
  Cle.enregistrer: 'Save',
  Cle.nomEnregistre: 'Name saved',
  Cle.statistiques: 'Statistics',
  Cle.partiesJouees: 'Games played',
  Cle.victoires: 'Wins',
  Cle.grainesCapturees: 'Seeds captured',
  Cle.reinitialiserStats: 'Reset statistics',
  Cle.parametres: 'Settings',
  Cle.sons: 'Sounds',
  Cle.vibrations: 'Vibration',
  Cle.langue: 'Language',
  Cle.theme: 'Theme',
  Cle.themeSombre: 'Dark',
  Cle.notifications: 'Notifications',
  Cle.basses: 'Bass',
  Cle.nomsJoueurs: 'Player names',
  Cle.nomSecond: 'Second player name',
  Cle.annuler: 'Cancel',
  Cle.francais: 'Français',
  Cle.anglais: 'English',
  Cle.reglesTitre: 'Songo rules',
  Cle.reglesSousTitre: 'Reference rules of the project, available offline.',
  Cle.materielTitre: 'Board and equipment',
  Cle.materielContenu:
      'Two players, NORTH and SOUTH. Each side has 7 pits with 5 seeds each at '
      'the start, 70 seeds in total. Each player has a store for captures. '
      'Facing your camp, pit 7 is on your left and pit 1 on your right.',
  Cle.tourTitre: 'A turn',
  Cle.tourContenu:
      'The player picks a non-empty pit of their side, takes all its seeds and '
      'sows them one by one, without skipping a pit. In their own camp they go '
      'right to left; in the opponent camp, left to right. Path: '
      'S1 → S2 → … → S7 → N1 → … → N7 → S1.',
  Cle.grandeCaseTitre: 'Big pit (14 seeds or more)',
  Cle.grandeCaseContenu:
      'The player makes a full lap of the board (13 seeds) without filling the '
      'starting pit, then sows the rest only in the opponent camp starting from '
      'their pit 1, looping if needed.',
  Cle.prisesTitre: 'Captures',
  Cle.prisesContenu:
      'If the last seed lands in an opponent pit (except pit 1) holding 2 to 4 '
      'seeds after sowing, the player captures that pit, then the previous '
      'opponent pits holding 2 to 4 seeds. Landing on opponent pit 1: no capture '
      'after a simple sowing; after a full lap, only the last seed is taken. '
      'Pit 1 can be captured as part of a chain.',
  Cle.solidariteTitre: 'Solidarity',
  Cle.solidariteContenu:
      'When all opponent pits are empty, the player must bring at least 7 seeds '
      'in one move. If impossible, they play the move bringing the most seeds. '
      'If no move reaches the opponent camp, the game ends.',
  Cle.interditsTitre: 'Forbidden moves',
  Cle.interditsContenu:
      'A capture that would empty the whole opponent camp is cancelled. Sowing '
      '1 or 2 seeds into the opponent camp from your pit 7 is forbidden; if '
      'forced, those seeds go to the opponent. A pit 7 with 3 seeds or more is '
      'allowed.',
  Cle.finTitre: 'End of game and result',
  Cle.finContenu:
      'The game ends when a player reaches 40 seeds, when fewer than 10 seeds '
      'remain on the board, when solidarity is impossible, or after 100 moves '
      'without a capture. Remaining seeds go to the owner of their camp. If no '
      'player exceeds 39 seeds the game is a draw (for example 38 to 32).',
  Cle.tutorielTitre: 'Tutorial',
  Cle.etapeSur: 'Step {etape} of {total}',
  Cle.precedent: 'Previous',
  Cle.suivant: 'Next',
  Cle.recommencerTutoriel: 'Restart tutorial',
  Cle.plateauTitre: 'The board',
  Cle.plateauTexte:
      'Songo is played by two on a board of 14 pits, 7 per player, each holding '
      '5 seeds at the start. Each player has a store for captures.',
  Cle.semisTitre: 'Sowing',
  Cle.semisTexte:
      'On their turn, the player empties one of their non-empty pits and sows '
      'the seeds one by one without skipping a pit. In their own camp they go '
      'right to left, in the opponent camp left to right: '
      'S1 → … → S7 → N1 → … → N7 → S1.',
  Cle.captureTitre: 'Capturing',
  Cle.captureTexte:
      'If the last seed lands in an opponent pit holding 2 to 4 seeds, the '
      'player captures that pit and the previous opponent pits holding 2 to 4 '
      'seeds. Opponent pit 1 is only captured in a chain or after a full lap '
      '(1 seed).',
  Cle.victoireTitre: 'Winning',
  Cle.victoireTexte:
      'The game ends at 40 captured seeds, when fewer than 10 seeds remain on '
      'the board, when solidarity is impossible, or after 100 moves without a '
      'capture. Remaining seeds go to the owner of their camp; without a player '
      'at 40, the game is a draw.',
  Cle.nomObligatoire: 'Name is required',
  Cle.nomMax20: '20 characters maximum',
  Cle.nomCaracteres: 'Letters, spaces, apostrophes and hyphens only',
  Cle.caseGraines: 'Pit {case}, {graines} seeds',
});

/// Textes de l'interface selon la langue choisie dans les paramètres.
final textesProvider = Provider<Textes>((ref) {
  final langue = ref.watch(reglagesProvider.select((r) => r.langue));
  return langue == 'en' ? textesEn : textesFr;
});
