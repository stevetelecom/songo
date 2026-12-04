# Cahier des charges — Application du jeu Songo

| | |
|---|---|
| **Projet** | Songo (Songo'o) : application Flutter Android et version web installable (PWA) |
| **Cadre** | Examen pratique, ESTLC Ambam, filière GSI |
| **Auteur** | Samuel (Mekontso Olivier Steve), GitHub : stevetelecom |
| **Version** | 1.1, 04 décembre 2026 |
| **Rendu** | Mardi 08 décembre 2026, 12h00 |
| **Statut** | Projet obligatoire |

---

## 1. Contexte et problématique

Le Songo est un jeu de stratégie traditionnel de la famille des jeux de semailles (mancala), pratiqué par le peuple Ekang au Cameroun, au Gabon et en Guinée équatoriale. Il se joue à deux sur un plateau de 2 rangées de 7 cases contenant 5 graines chacune.

La pratique repose surtout sur le plateau physique. L'existant en application mobile se limite à Songo Online (iOS, gratuit avec achats intégrés) : aucune solution Android clairement identifiée, pas de tutoriel en français, pas de mode hors-ligne dédié. Les règles varient selon les sources et un travail d'harmonisation est en cours dans la sous-région.

**Problématique :** comment offrir une application fiable, pédagogique, fonctionnant hors-ligne et installable sans passer par un store ?

## 2. Objectifs

- O1 : implémenter un moteur de jeu correct et testé (semis, captures, interdits, fin de partie) ;
- O2 : mode solo contre une IA à trois niveaux ;
- O3 : mode deux joueurs sur le même téléphone ;
- O4 : tutoriel interactif et règles consultables ;
- O5 : interface moderne, responsive, avec une identité culturelle ;
- O6 : fonctionnement 100 % hors-ligne, sans serveur ni base de données ;
- O7 : distribution hors Play Store : APK via GitHub Releases, PWA via Vercel.

## 3. Périmètre

### 3.1 Deux versions livrées
| Version | Technologie | Cible | Distribution |
|---|---|---|---|
| Application mobile | Flutter (Dart) | Android 8 ou supérieur | APK sur GitHub Releases |
| Version web installable | PWA (HTML, CSS, JavaScript) | Android, iPhone, ordinateur | Site hébergé sur Vercel |

La PWA sert aussi de maquette interactive et de vitrine : elle propose le téléchargement de l'APK.

### 3.2 Inclus
Moteur de jeu, plateau animé, mode solo (3 niveaux), mode local à deux, tutoriel, règles, statistiques locales, paramètres (sons, vibrations, langue).

### 3.3 Exclu de cette version
Comptes utilisateurs, parties en ligne, classement, back-office, paiements, publicité, publication sur les stores. Ces fonctions pourront être ajoutées dans une version ultérieure avec un backend (Supabase envisagé).

## 4. Acteur

| Acteur | Description | Droits |
|---|---|---|
| Joueur | Utilisateur de l'application, sans compte | Jouer en solo ou en local, apprendre, consulter les règles, voir ses statistiques, régler l'application |

## 5. Règles du jeu à implémenter

> Les sources divergent sur certains détails. Les règles ci-dessous sont la référence du projet et sont toutes paramétrables dans le moteur (5.7) pour s'aligner sur l'énoncé de l'enseignant.

### 5.1 Matériel et position initiale
Plateau de 14 cases (7 par joueur, numérotées de 1 à 7), 5 graines par case, 70 graines au total, un grenier par joueur.

### 5.2 Déroulement d'un tour
Les joueurs jouent à tour de rôle. Le joueur vide une de ses cases non vides et sème les graines une par une, sans sauter de case, dans le sens des aiguilles d'une montre, en bouclant sur les 14 cases. Un joueur doit jouer s'il le peut.

### 5.3 Semis de plus de 13 graines
La case de départ est sautée et la distribution continue exclusivement dans le camp adverse jusqu'à épuisement.

### 5.4 Capture
- La dernière graine tombe dans une case adverse contenant 1 à 3 graines avant le dépôt (2 à 4 après) : le joueur capture cette case ;
- La capture se poursuit en chaîne sur les cases adverses précédentes contenant 2 à 4 graines ;
- Les graines capturées vont dans le grenier du joueur ;
- Pas de capture si la dernière graine tombe dans la première case adverse.

### 5.5 Interdits et obligations
- Une capture qui viderait tout le camp adverse est annulée ;
- Si l'adversaire n'a plus de graines, le joueur doit lui en apporter ; si c'est impossible, la partie prend fin ;
- Il est interdit de semer 1 ou 2 graines chez l'adversaire depuis sa case 7, sauf coup unique possible ;
- Le moteur ne propose que les coups légaux.

### 5.6 Fin de partie
La partie s'arrête à 40 graines capturées (paramétrable) ou lorsqu'un joueur ne peut plus jouer. Les graines restantes vont au joueur qui a joué en dernier. Le plus gros total gagne ; égalité : match nul.

### 5.7 Paramétrage (objet RulesConfig)
| Paramètre | Défaut |
|---|---|
| casesParCamp / grainesInitiales | 7 / 5 |
| seuilVictoire | 40 |
| captureMin / captureMax | 2 / 4 |
| grandSemisSeuil | 13 |
| capturePremiereCaseAdverse | interdite |
| annulerCaptureTotale | oui |
| obligationNourrir | oui |
| restrictionCase7 | oui |

## 6. Exigences fonctionnelles

| ID | Exigence | Priorité |
|---|---|---|
| EF-01 | Initialiser une partie (position de départ, joueur qui commence) | Haute |
| EF-02 | Calculer les coups légaux du joueur courant | Haute |
| EF-03 | Appliquer un coup (semis, grand semis, capture en chaîne) | Haute |
| EF-04 | Détecter la fin de partie et désigner le vainqueur | Haute |
| EF-10 | Mode solo contre IA : facile, moyen, difficile | Haute |
| EF-11 | Mode deux joueurs sur le même appareil | Haute |
| EF-20 | Plateau 2 x 7 avec compteurs et greniers | Haute |
| EF-21 | Animation du semis graine par graine | Haute |
| EF-22 | Mise en évidence des cases jouables et des captures | Haute |
| EF-23 | Indication du tour courant et du score en direct | Haute |
| EF-24 | Sons et vibrations activables | Moyenne |
| EF-25 | Recommencer ou quitter avec confirmation | Moyenne |
| EF-30 | Tutoriel interactif en 4 étapes | Haute |
| EF-31 | Page des règles, disponible hors-ligne | Haute |
| EF-40 | Statistiques locales (parties, victoires, graines capturées) | Moyenne |
| EF-41 | Paramètres : sons, vibrations, langue (français, anglais) | Moyenne |
| EF-42 | Installation depuis le web (PWA) et téléchargement de l'APK | Haute |

## 7. Intelligence artificielle

- Algorithme Minimax avec élagage alpha-bêta appliqué au moteur de jeu ;
- Évaluation : différence de graines capturées en fin de ligne ;
- Niveaux : facile (profondeur 1 avec part d'aléatoire), moyen (profondeur 3), difficile (profondeur 5) ;
- Calcul hors du thread d'interface (isolate Flutter) pour garder 60 images/s ;
- Temps de réflexion maximal : 2 secondes par coup.

## 8. Exigences non fonctionnelles

| Domaine | Exigence |
|---|---|
| Performance | Démarrage inférieur à 3 s, animations fluides, coup IA en moins de 2 s |
| Compatibilité | Android 8 ou supérieur, téléphones et tablettes ; PWA sur navigateurs récents |
| Disponibilité | Toutes les fonctions disponibles sans connexion |
| Ergonomie | Prise en main sans lecture préalable, zones tactiles d'au moins 48 dp |
| Design | Moderne, responsive, icônes Material, polices Google Fonts, aucun emoji |
| Maintenabilité | Code structuré par couches, commenté, conforme aux guides officiels Dart et Flutter |
| Testabilité | Tests unitaires du moteur couvrant au moins 90 % des règles |
| Légèreté | APK de moins de 40 Mo |

## 9. Sécurité

- Application hors-ligne, sans compte ni serveur : aucune donnée personnelle collectée, surface d'attaque minimale ;
- Validation de toute saisie (nom de joueur) : longueur limitée, caractères autorisés filtrés, affichage sans interprétation HTML (protection XSS) ;
- Données stockées localement ne contenant aucun secret ;
- Aucune clé ni secret dans le code ni dans le dépôt ;
- APK signé ; empreinte SHA-256 publiée avec chaque version sur GitHub Releases pour vérifier l'intégrité ;
- PWA servie en HTTPS uniquement, avec en-têtes de sécurité (nosniff, X-Frame-Options, Referrer-Policy) ;
- Dépendances limitées et à jour, analyse statique (flutter analyze) à chaque push ;
- Note : si un champ mot de passe est ajouté plus tard (version en ligne), il comportera l'icône œil afficher/masquer.

## 10. Architecture technique

### 10.1 Principes
Architecture en couches, hors-ligne d'abord (offline-first) : le moteur de jeu est un module Dart pur, sans dépendance à Flutter, testé unitairement et réutilisé par l'IA et l'interface.

### 10.2 Choix technologiques
| Couche | Technologie |
|---|---|
| Interface | Flutter, Material 3, polices Google Fonts |
| Gestion d'état | Riverpod |
| Moteur et IA | Dart pur (dossier engine) |
| Stockage local | shared_preferences (réglages et statistiques) |
| Version web | PWA (manifest, service worker) |
| Versionnement | Git, GitHub (stevetelecom/songo) |
| CI/CD | GitHub Actions |

### 10.3 Organisation du code
```
lib/
  core/        theme, constants, utils (validation des entrées), widgets communs
  engine/      plateau, règles, coups, IA minimax (Dart pur)
  data/        models, repositories (stockage local)
  features/
    game/ tutorial/ rules/ profile/ settings/
      presentation/   écrans et widgets
      application/    providers Riverpod et logique d'écran
test/engine/   tests unitaires du moteur
assets/        images, sons
docs/          cahier des charges
```

### 10.4 Données locales
| Clé | Contenu |
|---|---|
| settings | sons, vibrations, langue |
| stats | parties jouées, victoires, graines capturées |
| player | nom de joueur validé |

## 11. Distribution et déploiement

| Livrable | Hébergement | Procédure |
|---|---|---|
| APK Android | GitHub Releases | flutter build apk, publication par gh release create, fichier songo.apk |
| PWA | Vercel | déploiement automatique à chaque push sur main |

- Lien de téléchargement stable : github.com/stevetelecom/songo/releases/latest/download/songo.apk ;
- La PWA propose un bouton de téléchargement de l'APK et l'installation sur l'écran d'accueil ;
- Au premier lancement, Android demande d'autoriser l'installation depuis une source inconnue (comportement normal hors Play Store) ;
- Pipeline GitHub Actions : analyse, tests, build de l'APK, puis publication d'une release à chaque tag de version.

## 12. Écrans

1. Accueil (jouer, apprendre, installation) 2. Choix du mode et du niveau 3. Partie 4. Fin de partie 5. Tutoriel 6. Règles 7. Profil, statistiques et paramètres.

## 13. Identité visuelle

Palette : vert forêt profond (fond), brun bois (plateau), or (graines et actions), rouge terre (captures), crème (texte clair). Police Poppins pour l'interface, Fraunces pour les titres. Icônes Material uniquement. Fond animé discret de graines. Logo : plateau de Songo stylisé. Toasts de confirmation pour les actions.

## 14. Qualité et livrables

### 14.1 Tests
Tests unitaires du moteur (semis, grand semis, captures simple et en chaîne, capture totale annulée, obligation de nourrir, restriction case 7, fin de partie) ; simulations IA contre IA ; test manuel sur appareil Android réel.

### 14.2 Livrables
Cahier des charges, maquette interactive (PWA), code source Flutter sur GitHub, APK sur GitHub Releases, PWA en ligne sur Vercel, documentation (README), support de présentation et démonstration.

## 15. Planning

| Date | Travaux |
|---|---|
| Vendredi 04 déc. | Existant, cahier des charges, maquette, création du projet Flutter |
| Samedi 05 déc. | Examen le matin ; moteur de jeu et tests l'après-midi |
| Dimanche 06 déc. | Écran de jeu, animations, IA, tutoriel |
| Lundi 07 déc. | Statistiques, paramètres, corrections, APK signé, GitHub Releases, PWA sur Vercel |
| Mardi 08 déc. matin | Derniers tests, README, livraison avant 12h00 |

## 16. Risques et parades

| Risque | Parade |
|---|---|
| Règles différentes de celles de l'enseignant | Moteur paramétrable, confirmation dès réception de l'énoncé |
| Délai très court avec l'examen | Priorités : moteur, jeu local, solo, puis le reste ; modules livrés un par un |
| Performance de l'IA | Isolate, profondeur adaptée, limite de temps |
| Réseau instable pour pousser sur GitHub | Commits locaux fréquents, push dès que la connexion revient |
| Blocage d'installation de l'APK par Android | Instructions claires dans la PWA et le README |

## 17. Critères d'acceptation

- Une partie complète se joue du début à la fin en solo et en local ;
- Les coups illégaux sont refusés et les captures conformes à la section 5 ;
- Tutoriel et règles accessibles sans connexion ;
- L'IA joue des coups valides aux trois niveaux en moins de 2 secondes ;
- L'APK téléchargé depuis GitHub Releases s'installe et s'exécute sans plantage sur Android 8 ou supérieur ;
- La PWA est accessible en HTTPS et installable ;
- Les tests unitaires du moteur passent à 100 %.

## 18. Sources

Règles : clubawale.com, songoj.com, wiki Mancala (Songo Ewondo), BoardGameGeek, Escale à jeux. Contexte culturel : Journal du Cameroun, Cameroon Tribune, Le360 Afrique. Existant : Songo Online (iOS). Classification : notice RAMEAU de la BnF.
